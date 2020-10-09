{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}

module Domain.Auth
  ( Auth (..),
    RegistrationError (..),
    Email (rawEmail),
    Password (rawPassword),
    AuthService (..),
  )
where

import ClassyPrelude
import Control.Monad
import Data.Aeson
import Data.Aeson.Casing
import Data.Aeson.Types
import Text.Regex.PCRE.Heavy

data Auth = Auth
  { authEmail :: Email,
    authPassword :: Password
  }
  deriving (Show, Eq, Generic)

instance ToJSON Auth where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON Auth where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

newtype Email = Email {rawEmail :: Text} deriving (Show, Eq, Ord, ToJSON)

instance FromJSON Email where
  parseJSON (String s) = return s >>= validateEmail
  parseJSON invalid = prependFailure "parsing Email failed, " (typeMismatch "String" invalid)

validateEmail :: Text -> Parser Email
validateEmail val =
  if val =~ [re|^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$|]
    then return $ Email val
    else fail "Not a valid email"

newtype Password = Password {rawPassword :: Text} deriving (Show, Eq, ToJSON)

instance FromJSON Password where
  parseJSON (String s) = return s >>= validatePassword
  parseJSON invalid = prependFailure "parsing Password failed, " (typeMismatch "String" invalid)

validatePassword :: Text -> Parser Password
validatePassword val =
  if length val >= 20
    then return $ Password val
    else fail "Password should be at least 20 characters"

class (Monad m) => AuthService m where
  register :: Auth -> m (Either RegistrationError Int)

data RegistrationError
  = RegistrationErrorIdNotReturned
  | RegistrationErrorEmailTaken
  | RegistrationErrorUnknown
