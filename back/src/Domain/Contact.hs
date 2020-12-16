module Domain.Contact where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.Types
import Domain.Address
import Domain.Auth
import Domain.User

data Contact = Contact
  { contactId :: UserId,
    contactFirstName :: Text,
    contactLastName :: Text,
    contactEmails :: [Email],
    contactPhoneNumbers :: [Text],
    contactAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance ToJSON Contact where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromRow Contact where
  fromRow =
    Contact <$> field
      <*> field
      <*> field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field