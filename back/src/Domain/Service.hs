module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Types

register :: (AuthRepo m, EmailNotifier m) => Auth -> CurrentUser -> m (Either RegistrationError ())
register auth user = runExceptT $ do
  vCode <- ExceptT $ insertUser auth user
  lift $ notifyEmailVerification (authEmail auth) vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m) => Auth -> m (Either LoginError (CurrentUserId, CurrentUser, SessionId))
login auth = do
  result <- getUserByAuth auth
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidAuth
    Just (_, _, False) ->
      return $ Left LoginErrorEmailNotVerified
    Just (currentUserId, user, True) -> do
      res <- newSession currentUserId user
      case res of
        Nothing ->
          return $ Left LoginErrorInvalidAuth
        Just sId' ->
          return $ Right (currentUserId, user, sId')

connect :: (SessionRepo m) => CurrentUserId -> SessionId -> m (Either ConnectionError CurrentUser)
connect currentUserId sessionId = do
  res <- isSessionValid currentUserId sessionId
  case res of
    Just user ->
      return $ Right user
    _ ->
      return $ Left ConnectionErrorInvalidSessionId

deleteAccount :: (AuthRepo m, SessionRepo m) => CurrentUserId -> Auth -> m (Either AccountDeletionError ())
deleteAccount currentUserId auth = do
  res <- deleteAuth auth
  case left (const AccountDeletionErrorUnknown) res of
    Left err ->
      return $ Left err
    Right _ -> do
      res' <- deleteSession currentUserId
      return $ left (const AccountDeletionErrorDeleteSessionError) res'

left :: (a -> c) -> Either a b -> Either c b
left f value =
  case value of
    Left a ->
      Left $ f a
    Right b ->
      Right b

logout :: (SessionRepo m) => CurrentUserId -> SessionId -> m (Either LogoutError ())
logout currentUserId sessionId = do
  res <- isSessionValid currentUserId sessionId
  case res of
    Just _ -> do
      deleteSession currentUserId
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

resetPassword :: (ResetPasswordRepo m, AuthRepo m) => Email -> Password -> ResetToken -> m (Either ResetPasswordError ())
resetPassword email password token = do
  isTokenValid <- checkResetToken email token
  if isTokenValid
    then do
      res' <- updatePassword email password
      case res' of
        Left err ->
          return $ Left err
        Right () -> do
          do deleteResetToken email
    else return $ Left ResetPasswordErrorInvalidToken

getUserDetails :: (UserRepo m) => CurrentUserId -> m (Either () UserDetails)
getUserDetails = selectUserDetails

setUserDetails :: (UserRepo m) => CurrentUserId -> UserDetails -> m (Either Text ())
setUserDetails = updateUserDetails

searchUsers :: (UserRepo m) => CurrentUserId -> Text -> m [User]
searchUsers = selectUsers

fetchPerson :: (UserRepo m, ContactRepo m, RequestRepo m) => CurrentUserId -> UserId -> m (Either Text Person)
fetchPerson currentUserId uId = do
  res <- getContactDetails currentUserId uId
  case res of
    Left _ -> do
      res2 <- selectUser currentUserId uId
      case res2 of
        Left err ->
          return $ Left err
        Right user -> do
          mSentRequest <- selectSentRequest currentUserId uId
          traceShowM mSentRequest
          mReceivedRequest <- selectReceivedRequest currentUserId uId
          traceShowM mReceivedRequest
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

createRequest :: (RequestRepo m) => CurrentUserId -> UserId -> m (Either RequestError ())
createRequest = insertRequest

fetchAllRequestsSent :: (RequestRepo m) => CurrentUserId -> m [SentRequest]
fetchAllRequestsSent = getPendingSentRequests

fetchAllRequestsReceived :: (RequestRepo m) => CurrentUserId -> m [ReceivedRequest]
fetchAllRequestsReceived = getPendingReceivedRequests

setRequestAccepted :: (RequestRepo m) => CurrentUserId -> RequestId -> m (Either Text ())
setRequestAccepted = updateRequestAccepted

setRequestDenied :: (RequestRepo m) => CurrentUserId -> RequestId -> m (Either Text ())
setRequestDenied = updateRequestDenied

fetchContacts :: (ContactRepo m) => CurrentUserId -> m [Contact]
fetchContacts = getContacts

fetchContactDetails :: (ContactRepo m) => CurrentUserId -> UserId -> m (Either Text UserDetails)
fetchContactDetails = getContactDetails