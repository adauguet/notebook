module Domain.AccountData where

import ClassyPrelude
import Data.Aeson
import Domain.Auth

data AccountData = AccountData
  { accountDataEmail :: Email,
    accountDataPassword :: Password,
    accountDataFirstName :: Text,
    accountDataLastName :: Text,
    accountDataShouldUseEmail :: Bool
  }
  deriving (Show, Eq, Generic)

instance FromJSON AccountData where
  parseJSON = withObject "AccountData" $ \o ->
    AccountData
      <$> o .: "email"
      <*> o .: "password"
      <*> o .: "first_name"
      <*> o .: "last_name"
      <*> o .: "should_use_email"
