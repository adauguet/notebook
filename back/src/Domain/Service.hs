module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Types

register :: (AuthRepo m, EmailNotifier m) => Auth -> User -> m (Either RegistrationError ())
register auth user = runExceptT $ do
  vCode <- ExceptT $ insertUser auth user
  lift $ notifyEmailVerification (authEmail auth) vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m) => Auth -> m (Either LoginError (UserId, User, SessionId))
login auth = do
  result <- getUserByAuth auth
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidAuth
    Just (_, _, False) ->
      return $ Left LoginErrorEmailNotVerified
    Just (userId, user, True) -> do
      res <- newSession userId user
      case res of
        Nothing ->
          return $ Left LoginErrorInvalidAuth
        Just sId' ->
          return $ Right (userId, user, sId')

connect :: (SessionRepo m) => UserId -> SessionId -> m (Either ConnectionError User)
connect userId sessionId = do
  res <- isSessionValid userId sessionId
  case res of
    Just user ->
      return $ Right user
    _ ->
      return $ Left ConnectionErrorInvalidSessionId

deleteAccount :: (AuthRepo m, SessionRepo m) => UserId -> Auth -> m (Either AccountDeletionError ())
deleteAccount userId auth = do
  res <- deleteAuth auth
  case left (\_ -> AccountDeletionErrorUnknown) res of
    Left err ->
      return $ Left err
    Right _ -> do
      res' <- deleteSession userId
      return $ left (\_ -> AccountDeletionErrorDeleteSessionError) res'

left :: (a -> c) -> Either a b -> Either c b
left f value =
  case value of
    Left a ->
      Left $ f a
    Right b ->
      Right b

logout :: (SessionRepo m) => UserId -> SessionId -> m (Either LogoutError ())
logout userId sessionId = do
  res <- isSessionValid userId sessionId
  case res of
    Just _ -> do
      deleteSession userId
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
          res'' <- deleteResetToken email
          return res''
    else return $ Left ResetPasswordErrorInvalidToken

getPersons :: (UserRepo m) => UserId -> m [Person]
getPersons = selectPersons

getUserDetails :: (UserRepo m) => UserId -> m (Either () UserDetails)
getUserDetails = selectUserDetails

setUserDetails :: (UserRepo m) => UserId -> UserDetails -> m (Either Text ())
setUserDetails = updateUserDetails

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

fetchContactDetails :: (ContactRepo m) => UserId -> ContactId -> m (Either Text ContactDetails)
fetchContactDetails = getContactDetails