module Domain.Address where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromRow

data Address = Address
  { addressStreet :: Maybe Text,
    addressStreetLine2 :: Maybe Text,
    addressPostalCode :: Maybe Text,
    addressCity :: Maybe Text,
    addressCountry :: Maybe Text
  }
  deriving (Show, Eq, Generic)

instance FromJSON Address where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON Address where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromRow Address where
  fromRow = Address <$> field <*> field <*> field <*> field <*> field