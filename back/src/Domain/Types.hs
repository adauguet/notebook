module Domain.Types where

import ClassyPrelude
import Control.Monad
import Data.Aeson
import Data.Aeson.Casing
import Data.Aeson.Types
import Domain.User
import Text.Regex.PCRE.Heavy

-- Auth

data Auth = Auth
  { authEmail :: Email,
    authPassword :: Password
  }
  deriving (Show, Eq, Generic)

-- data Username = Username
--   { usernameFirstName :: Text,
--     usernameLastName :: Text
--   }

-- data User = User
--   { userId :: UserId,
--     userFirstName :: Text,
--     userLastName :: Text,
--     userEmail :: Email
--   }

instance ToJSON Auth where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON Auth where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

newtype Email = Email {rawEmail :: Text} deriving (Show, Eq, Ord, ToJSON)

instance FromJSON Email where
  parseJSON (String s) = return s >>= withSmartConstructor mkEmail
  parseJSON invalid = prependFailure "parsing Email failed, " (typeMismatch "String" invalid)

mkEmail :: Text -> Either Text Email
mkEmail val =
  if val =~ [re|^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$|]
    then Right $ Email val
    else Left "Not a valid email"

newtype Password = Password {rawPassword :: Text} deriving (Show, Eq, ToJSON)

instance FromJSON Password where
  parseJSON (String s) = return s >>= withSmartConstructor mkPassword
  parseJSON invalid = prependFailure "parsing Password failed, " (typeMismatch "String" invalid)

mkPassword :: Text -> Either Text Password
mkPassword val =
  if length val >= 20
    then Right $ Password val
    else Left "Password should be at least 20 characters"

newtype UserId = UserId Int deriving (Show, Eq, ToJSON)

newtype SessionId = SessionId Text deriving (Show, Eq, ToJSON)

type VerificationCode = Text

type ResetToken = Text

class (Monad m) => AuthService m where
  register :: Auth -> User -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (UserId, User, SessionId))
  connect :: UserId -> SessionId -> m (Either ConnectionError User)
  deleteAccount :: UserId -> Auth -> m (Either AccountDeletionError ())
  logout :: UserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: Email -> Password -> ResetToken -> m (Either ResetPasswordError ())
  getUsers :: m (Either () [User])
  getUser :: UserId -> m (Either () User)

class (Monad m) => AuthRepo m where
  insertUser :: Auth -> User -> m (Either RegistrationError VerificationCode)
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  findUserByAuth :: Auth -> m (Maybe (UserId, User, Bool))
  deleteAuth :: Auth -> m (Either AccountDeletionError ())
  updatePassword :: Email -> Password -> m (Either ResetPasswordError ())

class (Monad m) => EmailNotifier m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()
  notifyPasswordReset :: Email -> ResetToken -> m ()

class (Monad m) => SessionRepo m where
  newSession :: UserId -> User -> m (Maybe SessionId)
  isSessionValid :: UserId -> SessionId -> m (Maybe User)
  deleteSession :: UserId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUsers :: m (Either () [User])
  selectUser :: UserId -> m (Either () User)

-- Errors

data EmailVerificationError
  = EmailVerificationErrorInvalidCode
  | EmailVerificationErrorInvalidEmail
  | EmailVerificationErrorEmailAlreadyVerified
  | EmailVerificationErrorUnknown Text
  deriving (Show, Eq)

data RegistrationError
  = RegistrationErrorEmailTaken
  | RegistrationErrorUnknown Text
  | RegistrationErrorSqlError Text
  deriving (Show, Eq)

data LoginError
  = LoginErrorInvalidAuth
  | LoginErrorEmailNotVerified
  deriving (Show, Eq)

data ConnectionError
  = ConnectionErrorInvalidSessionId
  deriving (Show, Eq)

data AccountDeletionError
  = AccountDeletionErrorInvalidAccount
  | AccountDeletionErrorUnknown
  | AccountDeletionErrorDeleteSessionError
  deriving (Show, Eq)

data LogoutError
  = LogoutErrorInvalidSession
  | LogoutErrorUnknown
  deriving (Show, Eq)

data ForgotPasswordError
  = ForgotPasswordErrorCouldNotCreateResetToken

data ResetPasswordError
  = ResetPasswordErrorInvalidToken
  | ResetPasswordErrorUnknwon

-- Helpers

withSmartConstructor :: (a -> Either Text b) -> a -> Parser b
withSmartConstructor constructor a =
  case constructor a of
    Left errs -> fail $ unpack errs
    Right val -> return val