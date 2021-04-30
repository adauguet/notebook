module Domain.Contact where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.Types
import Domain.Address
import Domain.Auth
import Domain.User

data Contact = Contact
  { contactId :: UserId,
    contactFirstName :: Text,
    contactLastName :: Text,
    contactAvatarURL :: Maybe Text,
    contactPhoneNumbers :: [Text],
    contactEmails :: [Email],
    contactAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance ToJSON Contact where
  toJSON (Contact uId firstName lastName avatarURL phoneNumbers emails addresses) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL,
        "phone_numbers" .= phoneNumbers,
        "emails" .= emails,
        "addresses" .= addresses
      ]

instance FromRow Contact where
  fromRow =
    Contact <$> field
      <*> field
      <*> field
      <*> field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field
