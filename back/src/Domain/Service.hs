module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Types

-- AuthService implementation

register :: (AuthRepo m, EmailNotifier m) => Auth -> m (Either RegistrationError ())
register auth = runExceptT $ do
  vCode <- ExceptT $ addAuth auth
  lift $ notifyEmailVerification (authEmail auth) vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m) => Auth -> m (Either LoginError SessionId)
login auth = do
  result <- findUserByAuth auth
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidAuth
    Just (_, False) ->
      return $ Left LoginErrorEmailNotVerified
    Just (_, True) -> do
      res <- newSession (authEmail auth)
      case res of
        Nothing ->
          return $ Left LoginErrorInvalidAuth
        Just sId' ->
          return $ Right sId'

connect :: (SessionRepo m) => Email -> SessionId -> m (Either ConnectionError ())
connect email sId = do
  res <- isSessionValid email sId
  case res of
    Just True ->
      return $ Right ()
    _ ->
      return $ Left ConnectionErrorInvalidSessionId

deleteAccount :: (AuthRepo m, SessionRepo m) => Auth -> m (Either AccountDeletionError ())
deleteAccount auth = do
  res <- deleteAuth auth
  case left (\_ -> AccountDeletionErrorUnknown) res of
    Left err ->
      return $ Left err
    Right _ -> do
      res' <- deleteSession (authEmail auth)
      return $ left (\_ -> AccountDeletionErrorDeleteSessionError) res'

left :: (a -> c) -> Either a b -> Either c b
left f value =
  case value of
    Left a ->
      Left $ f a
    Right b ->
      Right b

logout :: (SessionRepo m) => Email -> SessionId -> m (Either LogoutError ())
logout email sessionId = do
  res <- isSessionValid email sessionId
  case res of
    Just True -> do
      deleteSession email
    _ ->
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
