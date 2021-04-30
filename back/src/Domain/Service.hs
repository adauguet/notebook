{-# LANGUAGE DuplicateRecordFields #-}

module Domain.Service where

import ClassyPrelude hiding (mapM_)
import Control.Monad.Except
import Data.UUID
import Data.UUID.V4
import Domain.Types as D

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
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m, PasswordHasher m) => Auth -> m (Either LoginError (CurrentUser, SessionId))
login (Auth email password) = do
  result <- getCurrentUser email
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidEmail
    Just currentUser -> do
      hashedPassword <- hashPassword password (currentUserSalt currentUser)
      if hashedPassword /= D.currentUserHashedPassword currentUser
        then return $ Left LoginErrorInvalidPassword
        else
          if not $ D.currentUserIsEmailVerified currentUser
            then return $ Left LoginErrorEmailNotVerified
            else do
              res <- newSession (D.currentUserId currentUser)
              case res of
                Nothing ->
                  return $ Left LoginErrorCouldNotCreateSession
                Just sId' ->
                  return $ Right (currentUser, sId')

deleteAccount :: (AuthRepo m, SessionRepo m, PasswordHasher m) => UserId -> SessionId -> Auth -> m (Either AccountDeletionError ())
deleteAccount _ sId (Auth email password) = do
  mUser <- getCurrentUser email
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

logout :: (SessionRepo m) => UserId -> SessionId -> m (Either LogoutError ())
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
  mUser <- getCurrentUser email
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

authenticate :: (SessionRepo m) => SessionId -> m (Either Text UserId)
authenticate sessionId = do
  res <- isSessionValid sessionId
  case res of
    Just uId -> do
      return $ Right uId
    _ ->
      return $ Left "could not authenticate"

getUser :: (UserRepo m) => UserId -> m (Either Text User)
getUser = selectUser

getUserDetails :: (UserRepo m) => UserId -> m (Either Text UserDetails)
getUserDetails = selectUserDetails

setUserDetails :: (UserRepo m) => UserId -> UserDetails -> m (Either Text ())
setUserDetails = updateUserDetails

searchDirectory :: (UserRepo m) => UserId -> Text -> m (Either Text [DirectoryUser])
searchDirectory = selectDirectoryUsers

searchDirectory2 :: (UserRepo m) => UserId -> Text -> m (Either Text [DirectoryUser2])
searchDirectory2 = selectDirectoryUsers2

fetchPerson :: (UserRepo m, ContactRepo m, RequestRepo m) => UserId -> UserId -> m (Either Text Person)
fetchPerson cUserId uId = do
  res <- getContactDetails cUserId uId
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

getUsersCount :: (UserRepo m) => m (Either Text Int)
getUsersCount = selectUsersCount

createRequest :: (RequestRepo m, EmailNotifier m, UserRepo m) => UserId -> UserId -> m (Either CreateRequestError ())
createRequest senderId recipientId = runExceptT $ do
  ExceptT $ insertRequest senderId recipientId
  sender <- withExceptT CreateRequestErrorCouldNotFetchSender $ ExceptT $ selectUser senderId
  recipient <- withExceptT CreateRequestErrorCouldNotFetchRecipient $ ExceptT $ selectUser recipientId
  lift $ notifyRequest sender recipient

fetchAllRequestsSent :: (RequestRepo m) => UserId -> m [RequestedUser]
fetchAllRequestsSent = getPendingSentRequests

fetchAllRequestsReceived :: (RequestRepo m) => UserId -> m [RequestingUser]
fetchAllRequestsReceived = getPendingReceivedRequests

setRequestAccepted :: (RequestRepo m, EmailNotifier m, UserRepo m) => UserId -> UserId -> m (Either Text ())
setRequestAccepted uId senderId = runExceptT $ do
  ExceptT $ updateRequestAccepted uId senderId
  recipient <- ExceptT $ selectUser uId
  sender <- ExceptT $ selectUser senderId
  _ <- lift $ notifyRequestAccept sender recipient
  return ()

setRequestIgnored :: (RequestRepo m) => UserId -> UserId -> m (Either Text ())
setRequestIgnored = updateRequestIgnored

cancelRequest :: (RequestRepo m) => UserId -> UserId -> m (Either Text ())
cancelRequest = deleteRequest

fetchContacts :: (ContactRepo m) => UserId -> m [Contact]
fetchContacts = getContacts

fetchContactDetails :: (ContactRepo m) => UserId -> UserId -> m (Either Text UserDetails)
fetchContactDetails = getContactDetails

getCounters :: (RequestRepo m, ContactRepo m) => UserId -> m (Either Text Counters)
getCounters uId = runExceptT $ do
  contactsCount <- ExceptT $ getContactsCount uId
  sentRequestsCount <- ExceptT $ getSentRequestsCount uId
  receivedRequestsCount <- ExceptT $ getReceivedRequestsCount uId
  return $ Counters contactsCount sentRequestsCount receivedRequestsCount

createInvite :: (InviteRepo m, UserRepo m, EmailNotifier m) => UserId -> Email -> m (Either CreateInviteError ())
createInvite uId email = do
  res <- selectUserByEmail email
  case res of
    Left D.SelectUserByEmailErrorNotFound -> runExceptT $ do
      user <- withExceptT CreateInviteErrorCountNotSelectUser $ ExceptT $ selectUser uId
      ExceptT $ insertInvite uId email
      lift $ notifyInvite user email
      return ()
    Left (D.SelectUserByEmailErrorUnexpected e) ->
      return $ Left $ D.CreateInviteErrorCouldNotSelectUserByEmail e
    Left (D.SelectUserByEmailMultipleResults count) ->
      return $ Left $ D.CreateInviteErrorCouldNotSelectUserByEmail $ "multiple results" <> tshow count
    Right _ ->
      return $ Left D.CreateInviteErrorUserAlreadyExists

setAvatar :: (AvatarRepo m, MonadIO m, UserRepo m) => UserId -> LByteString -> m (Either Text ())
setAvatar uId bytes = do
  uuid <- toText <$> liftIO nextRandom
  res <- storeAvatar uuid bytes
  case res of
    Left err ->
      return $ Left err
    Right _ -> do
      _ <- updateUserAvatarURL uId uuid
      res2 <- selectUser uId
      case res2 of
        Left err ->
          return $ Left err
        Right user ->
          case userAvatarURL user of
            Just url ->
              deleteAvatar url
            Nothing ->
              return $ Right ()