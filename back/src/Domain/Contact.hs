module Domain.Contact where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Domain.Auth
import Web.Scotty

data Contact = Contact
  { contactId :: ContactId,
    contactFirstName :: Text,
    contactLastName :: Text,
    contactEmail :: Maybe Email,
    contactPhoneNumber :: Maybe Text
  }
  deriving (Show, Eq, Generic)

instance ToJSON Contact where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromRow Contact where
  fromRow = Contact <$> field <*> field <*> field <*> field <*> field

newtype ContactId = ContactId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField, Parsable)