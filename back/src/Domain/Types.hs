module Domain.Types
  ( Auth (..),
    RegistrationError (..),
    Email (rawEmail),
    Password (rawPassword),
    AuthService (..),
    mkPassword,
    mkEmail,
    VerificationCode,
    EmailVerificationError (..),
    UserId (..),
    LoginError (..),
    SessionId (..),
    ConnectionError (..),
  )
where

import ClassyPrelude
import Control.Monad
import Data.Aeson
import Data.Aeson.Casing
import Data.Aeson.Types
import Text.Regex.PCRE.Heavy

-- Auth

data Auth = Auth
  { authEmail :: Email,
    authPassword :: Password
  }
  deriving (Show, Eq, Generic)

instance ToJSON Auth where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON Auth where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

-- Email

newtype Email = Email {rawEmail :: Text} deriving (Show, Eq, Ord, ToJSON)

instance FromJSON Email where
  parseJSON (String s) = return s >>= withSmartConstructor mkEmail
  parseJSON invalid = prependFailure "parsing Email failed, " (typeMismatch "String" invalid)

mkEmail :: Text -> Either Text Email
mkEmail val =
  if val =~ [re|^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$|]
    then Right $ Email val
    else Left "Not a valid email"

-- Password

newtype Password = Password {rawPassword :: Text} deriving (Show, Eq, ToJSON)

instance FromJSON Password where
  parseJSON (String s) = return s >>= withSmartConstructor mkPassword
  parseJSON invalid = prependFailure "parsing Password failed, " (typeMismatch "String" invalid)

mkPassword :: Text -> Either Text Password
mkPassword val =
  if length val >= 20
    then Right $ Password val
    else Left "Password should be at least 20 characters"

-- UserId

newtype UserId = UserId Int deriving (Show, Eq, ToJSON)

-- SessionId

newtype SessionId = SessionId Text deriving (Show, Eq, ToJSON)

-- AuthService

class (Monad m) => AuthService m where
  register :: Auth -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError SessionId)
  connect :: Email -> SessionId -> m (Either ConnectionError ())

type VerificationCode = Text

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
  deriving (Show, Eq)

data LoginError
  = LoginErrorInvalidAuth
  | LoginErrorEmailNotVerified
  deriving (Show, Eq)

data ConnectionError
  = ConnectionErrorInvalidSessionId
  deriving (Show, Eq)

-- Helpers

withSmartConstructor :: (a -> Either Text b) -> a -> Parser b
withSmartConstructor constructor a =
  case constructor a of
    Left errs -> fail $ unpack errs
    Right val -> return val