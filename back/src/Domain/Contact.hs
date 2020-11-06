module Domain.Contact where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromRow
import Domain.Auth

data Contact = Contact
  { contactFirstName :: Text,
    contactLastName :: Text,
    contactEmail :: Email
  }
  deriving (Show, Eq, Generic)

instance ToJSON Contact where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromRow Contact where
  fromRow = Contact <$> field <*> field <*> field