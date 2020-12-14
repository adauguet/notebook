{-# LANGUAGE DuplicateRecordFields #-}

module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Types as D

register :: (AuthRepo m, EmailNotifier m, SaltProvider m, PasswordHasher m, EmailRepo m) => AccountData -> m (Either RegistrationError ())
register (AccountData email password firstName lastName shouldUseEmail) = runExceptT $ do
  (Salt salt) <- lift $ generateSalt 64
  (HashedPassword hashedPassword) <- lift $ hashPassword password (Salt salt)
  (uId, vCode) <- ExceptT $ insertUser email (HashedPassword hashedPassword) (Salt salt) firstName lastName
  if shouldUseEmail
    then do
      _ <- withExceptT RegistrationErrorUnknown $ ExceptT $ insertEmail uId email
      lift $ notifyEmailVerification email vCode
    else lift $ notifyEmailVerification email vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m, PasswordHasher m) => Auth -> m (Either LoginError (CurrentUser, SessionId))
login (Auth email password) = do
  result <- getCurrentUser email
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidAuth
    Just currentUser -> do
      hashedPassword <- hashPassword password (currentUserSalt currentUser)
      if hashedPassword /= D.currentUserHashedPassword currentUser
        then return $ Left LoginErrorInvalidAuth
        else
          if not $ D.currentUserIsEmailVerified currentUser
            then return $ Left LoginErrorEmailNotVerified
            else do
              res <- newSession currentUser
              case res of
                Nothing ->
                  return $ Left LoginErrorInvalidAuth
                Just sId' ->
                  return $ Right (currentUser, sId')

connect :: (SessionRepo m) => UserId -> SessionId -> m (Either ConnectionError User)
connect uId sessionId = do
  res <- isSessionValid uId sessionId
  case res of
    Just user ->
      return $ Right user
    _ ->
      return $ Left ConnectionErrorInvalidSessionId

deleteAccount :: (AuthRepo m, SessionRepo m, PasswordHasher m) => UserId -> Auth -> m (Either AccountDeletionError ())
deleteAccount uId (Auth email password) = do
  mUser <- getCurrentUser email
  case mUser of
    Just user -> do
      hashedPassword <- hashPassword password (currentUserSalt user)
      res <- deleteAuth email hashedPassword
      case res of
        Left err ->
          return $ Left err
        Right _ -> do
          res' <- deleteSession uId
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
logout uId sessionId = do
  res <- isSessionValid uId sessionId
  case res of
    Just _ -> do
      deleteSession uId
    Nothing ->
      return $ Left LogoutErrorInvalidSession

forgotPassword :: (ResetPasswordRepo m, EmailNotifier m) => Email -> m (Either ForgotPasswordError ())
forgotPassword email = do
  res <- newResetToken email
  case res of
    Left err ->
      return $ Left err
    Right token -> do
      notifyPasswordReset email token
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

getUserDetails :: (UserRepo m) => UserId -> m (Either () UserDetails)
getUserDetails = selectUserDetails

setUserDetails :: (UserRepo m) => UserId -> UserDetails -> m (Either Text ())
setUserDetails = updateUserDetails

searchUsers :: (UserRepo m) => UserId -> Text -> m [User]
searchUsers = selectUsers

fetchPerson :: (UserRepo m, ContactRepo m, RequestRepo m) => UserId -> UserId -> m (Either Text Person)
fetchPerson cUserId uId = do
  res <- getContactDetails cUserId uId
  case res of
    Left _ -> do
      res2 <- selectUser cUserId uId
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

createRequest :: (RequestRepo m) => UserId -> UserId -> m (Either RequestError ())
createRequest = insertRequest

fetchAllRequestsSent :: (RequestRepo m) => UserId -> m [SentRequest]
fetchAllRequestsSent = getPendingSentRequests

fetchAllRequestsReceived :: (RequestRepo m) => UserId -> m [ReceivedRequest]
fetchAllRequestsReceived = getPendingReceivedRequests

setRequestAccepted :: (RequestRepo m) => UserId -> RequestId -> m (Either Text ())
setRequestAccepted = updateRequestAccepted

setRequestDenied :: (RequestRepo m) => UserId -> RequestId -> m (Either Text ())
setRequestDenied = updateRequestDenied

fetchContacts :: (ContactRepo m) => UserId -> m [Contact]
fetchContacts = getContacts

fetchContactDetails :: (ContactRepo m) => UserId -> UserId -> m (Either Text UserDetails)
fetchContactDetails = getContactDetails