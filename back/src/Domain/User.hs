module Domain.User where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing

data User = User
  { userFirstName :: Text,
    userLastName :: Text
  }
  deriving (Show, Eq, Generic)

instance FromJSON User where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON User where
  toJSON = genericToJSON $ aesonPrefix snakeCase
