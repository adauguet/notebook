module Domain.User where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow

data User = User
  { userFirstName :: Text,
    userLastName :: Text
  }
  deriving (Show, Eq, Generic)

instance ToJSON User where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON User where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow User where
  fromRow = User <$> field <*> field

newtype UserId = UserId Int deriving (Show, Eq, ToJSON, FromJSON)
