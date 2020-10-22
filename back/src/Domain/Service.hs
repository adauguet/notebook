module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Types
import Text.StringRandom

-- postgres
class (Monad m) => AuthRepo m where
  addAuth :: Auth -> m (Either RegistrationError VerificationCode)
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  findUserByAuth :: Auth -> m (Maybe (UserId, Bool))

-- sendgrid
class (Monad m) => EmailVerificationNotif m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()

-- redis
class (Monad m) => SessionRepo m where
  newSession :: Email -> SessionId -> m (Maybe SessionId)
  isSessionValid :: Email -> SessionId -> m (Maybe Bool)

register :: (AuthRepo m, EmailVerificationNotif m) => Auth -> m (Either RegistrationError ())
register auth = runExceptT $ do
  vCode <- ExceptT $ addAuth auth
  lift $ notifyEmailVerification (authEmail auth) vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail = setEmailVerified

login :: (AuthRepo m, SessionRepo m, MonadIO m) => Auth -> m (Either LoginError SessionId)
login auth = do
  result <- findUserByAuth auth
  case result of
    Nothing ->
      return $ Left LoginErrorInvalidAuth
    Just (_, False) ->
      return $ Left LoginErrorEmailNotVerified
    Just (_, True) -> do
      sId <- liftIO newSessionId
      res <- newSession (authEmail auth) sId
      case res of
        Nothing ->
          return $ Left LoginErrorInvalidAuth
        Just sId' ->
          return $ Right sId'

newSessionId :: IO SessionId
newSessionId =
  fmap SessionId $ stringRandomIO "[A-Za-z0-9]{32}"

connect :: (SessionRepo m) => Email -> SessionId -> m (Either ConnectionError ())
connect email sId = do
  res <- isSessionValid email sId
  case res of
    Just True ->
      return $ Right ()
    _ ->
      return $ Left ConnectionErrorInvalidSessionId