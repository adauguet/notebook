module Domain.AccountData where

import ClassyPrelude
import Data.Aeson
import Domain.Auth

data AccountData = AccountData
  { accountDataEmail :: Email,
    accountDataPassword :: Password,
    accountDataFirstName :: Text,
    accountDataLastName :: Text
  }
  deriving (Show, Eq, Generic)

instance FromJSON AccountData where
  parseJSON = withObject "AccountData" $ \o ->
    AccountData
      <$> o .: "email"
      <*> o .: "password"
      <*> o .: "given_name"
      <*> o .: "family_name"
