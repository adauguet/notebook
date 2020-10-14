module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Auth
import Text.StringRandom

class (Monad m) => AuthRepo m where
  addAuth :: Auth -> VerificationCode -> m (Either RegistrationError ())

class (Monad m) => EmailVerificationNotif m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()

register :: (AuthRepo m, MonadIO m, EmailVerificationNotif m) => Auth -> m (Either RegistrationError ())
register auth = runExceptT $ do
  vCode <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  ExceptT $ addAuth auth vCode
  lift $ notifyEmailVerification (authEmail auth) vCode