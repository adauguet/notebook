module Domain.CurrentUser where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.ToField

newtype CurrentUserId = CurrentUserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

data CurrentUser = CurrentUser
  { currentUserFirstName :: Text,
    currentUserLastName :: Text
  }
  deriving (Show, Eq, Generic)

instance FromJSON CurrentUser where
  parseJSON = withObject "CurrentUser" $ \o ->
    CurrentUser
      <$> o .: "first_name"
      <*> o .: "last_name"

instance ToJSON CurrentUser where
  toJSON (CurrentUser firstName lastName) =
    object
      [ "first_name" .= firstName,
        "last_name" .= lastName
      ]