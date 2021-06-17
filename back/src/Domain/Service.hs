{-# LANGUAGE DuplicateRecordFields #-}

module Domain.Service where

import ClassyPrelude hiding (handle, mapM_)
import Control.Monad.Except
import Data.UUID
import Domain.Types hiding (setCurrentUserAddresses, setCurrentUserEmails, setCurrentUserPhoneNumbers)

register :: (AuthRepo m, EmailNotifier m, SaltProvider m, PasswordHasher m, EmailRepo m, InviteRepo m, RequestRepo m, UserRepo m) => AccountData -> m (Either RegistrationError ())
register (AccountData email password firstName lastName) = runExceptT $ do
  -- generate salt, hash password
  (Salt salt) <- lift $ generateSalt 64
  (HashedPassword hashedPassword) <- lift $ hashPassword password (Salt salt)
  -- insert user
  (uId, vCode) <- ExceptT $ insertUser email (HashedPassword hashedPassword) (Salt salt) firstName lastName
  -- insert email as first email
  _ <- withExceptT RegistrationErrorUnknown $ ExceptT $ insertEmail uId email
  -- select invites, create requests, delete invites
  sendersIds <- withExceptT RegistrationErrorCouldNotSelectInvites $ ExceptT $ selectInvitesSendersIds email
  lift $ mapM_ (`insertRequest` uId) sendersIds
  _ <- withExceptT RegistrationErrorCouldNotDeleteInvites $ ExceptT $ deleteInvites email
  -- send email verification email
  user <- withExceptT RegistrationErrorCouldNotSelectUser $ ExceptT $ selectUser uId
  _ <- lift $ notifyEmailVerification user vCode
  lift $ notifyNewAccountCreated firstName lastName

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = updateEmailVerified

login :: (AuthRepo m, SessionRepo m, PasswordHasher m, UserRepo m) => Auth -> m (Either LoginError (CurrentUserDetails, SessionId))
login (Auth email password) = do
  result <- selectCurrentUserFromEmail email
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidEmail
    Just currentUser -> do
      hashedPassword <- hashPassword password (currentUserSalt currentUser)
      if hashedPassword /= currentUserHashedPassword currentUser
        then return $ Left LoginErrorInvalidPassword
        else
          if not $ currentUserIsEmailVerified currentUser
            then return $ Left LoginErrorEmailNotVerified
            else do
              res <- newSession (currentUserId currentUser)
              case res of
                Nothing ->
                  return $ Left LoginErrorCouldNotCreateSession
                Just sId' -> do
                  res2 <- selectCurrentUserDetails (currentUserId currentUser)
                  case res2 of
                    Left _ ->
                      return $ Left LoginErrorCouldNotCreateSession
                    Right details ->
                      return $ Right (details, sId')

deleteAccount :: (AuthRepo m, SessionRepo m, PasswordHasher m) => CurrentUserId -> SessionId -> Auth -> m (Either AccountDeletionError ())
deleteAccount _ sId (Auth email password) = do
  mUser <- selectCurrentUserFromEmail email
  case mUser of
    Just user -> do
      hashedPassword <- hashPassword password (currentUserSalt user)
      res <- deleteAuth email hashedPassword
      case res of
        Left err ->
          return $ Left err
        Right _ -> do
          res' <- deleteSession sId
          return $ left (const AccountDeletionErrorDeleteSessionError) res'
    Nothing ->
      return $ Left AccountDeletionErrorInvalidAuth

left :: (a -> c) -> Either a b -> Either c b
left f value =
  case value of
    Left a ->
      Left $ f a
    Right b ->
      Right b

logout :: (SessionRepo m) => CurrentUserId -> SessionId -> m (Either LogoutError ())
logout _ = deleteSession

forgotPassword :: (ResetPasswordRepo m, EmailNotifier m, UserRepo m) => Email -> m (Either ForgotPasswordError ())
forgotPassword email = do
  res <- newResetToken email
  case res of
    Left err ->
      return $ Left err
    Right token -> do
      res2 <- selectUserByEmail email
      case res2 of
        Left _ ->
          return $ Left ForgotPasswordErrorCouldNotSelectUser
        Right user -> do
          notifyPasswordReset user token
          return $ Right ()

resetPassword :: (ResetPasswordRepo m, AuthRepo m, PasswordHasher m) => ResetPasswordData -> m (Either ResetPasswordError ())
resetPassword (ResetPasswordData email password token) = do
  mUser <- selectCurrentUserFromEmail email
  case mUser of
    Just user -> do
      hashedPassword <- hashPassword password (currentUserSalt user)
      isTokenValid <- checkResetToken email token
      if isTokenValid
        then do
          res' <- updatePassword email hashedPassword
          case res' of
            Left err ->
              return $ Left err
            Right () ->
              deleteResetToken email
        else return $ Left ResetPasswordErrorInvalidToken
    Nothing ->
      return $ Left ResetPasswordErrorInvalidAuth

authenticate :: (SessionRepo m) => SessionId -> m (Either Text CurrentUserId)
authenticate sessionId = do
  res <- isSessionValid sessionId
  case res of
    Just uId -> do
      return $ Right uId
    _ ->
      return $ Left "could not authenticate"

getCurrentUserDetails :: (UserRepo m) => CurrentUserId -> m (Either Text CurrentUserDetails)
getCurrentUserDetails = selectCurrentUserDetails

getUser :: (UserRepo m) => UserId -> m (Either Text User)
getUser = selectUser

setCurrentUserDetails :: (UserRepo m, PhoneNumberRepo m, EmailRepo m, AddressRepo m) => CurrentUserId -> CurrentUserDetailsData -> m (Either Text ())
setCurrentUserDetails uId (CurrentUserDetailsData prefix givenName middleName familyName previousFamilyName suffix _ phoneNumbers emails addresses) = runExceptT $ do
  -- compute the name
  let name = Name prefix givenName middleName familyName previousFamilyName suffix
  -- update name
  _ <- ExceptT $ updateCurrentUserName uId name
  -- update phone numbers
  _ <- ExceptT $ setCurrentUserPhoneNumbers uId phoneNumbers
  -- update emails
  _ <- ExceptT $ setCurrentUserEmails uId emails
  -- update addresses
  ExceptT $ setCurrentUserAddresses uId addresses

searchDirectory :: (UserRepo m) => CurrentUserId -> Text -> m (Either Text [DirectoryUser])
searchDirectory = selectDirectoryUsers

searchDirectory2 :: (UserRepo m) => CurrentUserId -> Text -> m (Either Text [DirectoryUser2])
searchDirectory2 = selectDirectoryUsers2

fetchPerson :: (UserRepo m, ContactRepo m, RequestRepo m) => CurrentUserId -> UserId -> m (Either Text Person)
fetchPerson cUserId uId = do
  res <- selectContactDetails cUserId uId
  case res of
    Left _ -> do
      res2 <- selectUser uId
      case res2 of
        Left err ->
          return $ Left err
        Right user -> do
          mSentRequest <- selectSentRequest cUserId uId
          mReceivedRequest <- selectReceivedRequest cUserId uId
          case (mSentRequest, mReceivedRequest) of
            (Just sentRequest, Nothing) ->
              return $ Right $ PersonAskedUser sentRequest
            (Nothing, Just receivedRequest) ->
              return $ Right $ PersonAskingUser receivedRequest
            (Nothing, Nothing) ->
              return $ Right $ PersonUser user
            (Just _, Just _) ->
              return $ Left "Could not create person"
    Right details ->
      return $ Right $ PersonContact details

createRequest :: (RequestRepo m, EmailNotifier m, UserRepo m) => CurrentUserId -> UserId -> m (Either CreateRequestError ())
createRequest senderId recipientId = runExceptT $ do
  ExceptT $ insertRequest senderId recipientId
  sender <- withExceptT CreateRequestErrorCouldNotFetchSender $ ExceptT $ selectCurrentUser senderId
  recipient <- withExceptT CreateRequestErrorCouldNotFetchRecipient $ ExceptT $ selectUser recipientId
  lift $ notifyRequest sender recipient

fetchAllRequestsSent :: (RequestRepo m) => CurrentUserId -> m [RequestedUser]
fetchAllRequestsSent = selectPendingSentRequests

fetchAllRequestsReceived :: (RequestRepo m) => CurrentUserId -> m [RequestingUser]
fetchAllRequestsReceived = selectPendingReceivedRequests

setRequestAccepted :: (RequestRepo m, EmailNotifier m, UserRepo m) => CurrentUserId -> UserId -> m (Either Text ())
setRequestAccepted cuId senderId = runExceptT $ do
  ExceptT $ updateRequestAccepted cuId senderId
  recipient <- ExceptT $ selectCurrentUser cuId
  sender <- ExceptT $ selectUser senderId
  _ <- lift $ notifyRequestAccept sender recipient
  return ()

setRequestIgnored :: (RequestRepo m) => CurrentUserId -> UserId -> m (Either Text ())
setRequestIgnored = updateRequestIgnored

cancelRequest :: (RequestRepo m) => CurrentUserId -> UserId -> m (Either Text ())
cancelRequest = deleteRequest

fetchDetailedContacts :: (ContactRepo m) => CurrentUserId -> m [ContactUser]
fetchDetailedContacts = selectDetailedContacts

fetchContactDetails :: (ContactRepo m) => CurrentUserId -> UserId -> m (Either Text ContactUser)
fetchContactDetails = selectContactDetails

getCurrentUserCounters :: (RequestRepo m, ContactRepo m) => CurrentUserId -> m (Either Text Counters)
getCurrentUserCounters uId = runExceptT $ do
  contactsCount <- ExceptT $ selectContactsCount uId
  sentRequestsCount <- ExceptT $ selectSentRequestsCount uId
  receivedRequestsCount <- ExceptT $ selectReceivedRequestsCount uId
  return $ Counters contactsCount sentRequestsCount receivedRequestsCount

createInvite :: (InviteRepo m, UserRepo m, EmailNotifier m) => CurrentUserId -> Email -> m (Either CreateInviteError ())
createInvite uId email = do
  res <- selectUserByEmail email
  case res of
    Left SelectUserByEmailErrorNotFound -> runExceptT $ do
      user <- withExceptT CreateInviteErrorCountNotSelectCurrentUser $ ExceptT $ selectCurrentUser uId
      ExceptT $ insertInvite uId email
      lift $ notifyInvite user email
      return ()
    Left (SelectUserByEmailErrorUnexpected e) ->
      return $ Left $ CreateInviteErrorCouldNotSelectUserByEmail e
    Left (SelectUserByEmailMultipleResults count) ->
      return $ Left $ CreateInviteErrorCouldNotSelectUserByEmail $ "multiple results" <> tshow count
    Right _ ->
      return $ Left CreateInviteErrorUserAlreadyExists

setCurrentUserName :: (UserRepo m) => CurrentUserId -> Name -> m (Either Text ())
setCurrentUserName = updateCurrentUserName

setCurrentUserPhoneNumbers :: (PhoneNumberRepo m) => CurrentUserId -> [PhoneNumber] -> m (Either Text ())
setCurrentUserPhoneNumbers uId phoneNumbers = runExceptT $ do
  ExceptT $ deletePhoneNumbers uId
  ExceptT $ insertPhoneNumbers uId phoneNumbers

setCurrentUserEmails :: (EmailRepo m) => CurrentUserId -> [Email] -> m (Either Text ())
setCurrentUserEmails uId emails = runExceptT $ do
  ExceptT $ deleteEmails uId
  ExceptT $ insertEmails uId emails

setCurrentUserAddresses :: (AddressRepo m) => CurrentUserId -> [Address] -> m (Either Text ())
setCurrentUserAddresses uId addresses = runExceptT $ do
  ExceptT $ deleteAddresses uId
  ExceptT $ insertAddresses uId addresses

completeOnboarding :: (UserRepo m) => CurrentUserId -> m (Either Text ())
completeOnboarding = updateHasCompletedOnboarding

createCards :: (CardRepo m) => CurrentUserId -> [CardData] -> m (Either Text ())
createCards = insertCards

fetchContacts :: (ContactRepo m) => CurrentUserId -> m (Either Text [Contact])
fetchContacts = selectContacts

setCard :: (CardRepo m) => CurrentUserId -> CardId -> CardData -> m (Either Text Card)
setCard cUId cardId card = do
  _ <- updateCard cUId cardId card
  selectContactCard cUId cardId

getCard :: (CardRepo m) => CurrentUserId -> CardId -> m (Either Text Card)
getCard = selectContactCard

removeCard :: (CardRepo m) => CurrentUserId -> CardId -> m (Either Text ())
removeCard = deleteCard

createCard :: (CardRepo m) => CurrentUserId -> CardData -> m (Either Text CardId)
createCard cUId card = do
  let uId = toUserId cUId
   in insertCard uId card

createForm :: (FormRepo m) => CurrentUserId -> FormData -> m (Either Text Form)
createForm cUId formData = runExceptT $ do
  fId <- ExceptT $ insertForm cUId formData
  ExceptT $ selectForm fId

putForm :: (FormRepo m) => CurrentUserId -> FormId -> FormData -> m (Either Text ())
putForm = updateForm

removeForm :: (FormRepo m) => CurrentUserId -> FormId -> m (Either Text ())
removeForm = deleteForm

getForm :: (FormRepo m) => FormId -> m (Either Text Form)
getForm = selectForm

getFormByUUID :: (FormRepo m) => UUID -> m (Either Text Form)
getFormByUUID = selectFormByUUID

getForms :: (FormRepo m) => CurrentUserId -> m (Either Text [Form])
getForms = selectForms

postFormAnswer :: (FormRepo m, FormAnswerRepo m) => UUID -> FormAnswerData -> m (Either Text ())
postFormAnswer uuid answer = runExceptT $ do
  form <- ExceptT $ selectFormByUUID uuid
  ExceptT $ insertFormAnswer (formId form) answer

getFormAnswers :: (FormAnswerRepo m) => CurrentUserId -> FormId -> m (Either Text [FormAnswer])
getFormAnswers _ fId = runExceptT $ do
  rows <- ExceptT $ selectFormAnswers fId
  return $ formAnswerFromRow <$> rows
