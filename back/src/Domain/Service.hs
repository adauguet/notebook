module Domain.Service where

import ClassyPrelude
import Control.Monad.Except
import Domain.Auth
import Text.StringRandom

-- typically postgres
class (Monad m) => AuthRepo m where
  addAuth :: Auth -> VerificationCode -> m (Either RegistrationError ())
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())

-- typically sendgrid
class (Monad m) => EmailVerificationNotif m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()

register :: (AuthRepo m, MonadIO m, EmailVerificationNotif m) => Auth -> m (Either RegistrationError ())
register auth = runExceptT $ do
  vCode <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  ExceptT $ addAuth auth vCode
  lift $ notifyEmailVerification (authEmail auth) vCode

verifyEmail :: (AuthRepo m) => Email -> VerificationCode -> m (Either EmailVerificationError ())
verifyEmail email vCode =
  setEmailVerified email vCode
