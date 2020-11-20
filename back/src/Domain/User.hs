module Domain.User where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Domain.Address
import Domain.Auth
import Domain.PhoneNumber

newtype UserId = UserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

data User = User
  { userId :: UserId,
    userFirstName :: Text,
    userLastName :: Text
  }
  deriving (Show, Eq, Generic)

instance ToJSON User where
  toJSON (User uId firstName lastName) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName
      ]

instance FromJSON User where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow User where
  fromRow = User <$> field <*> field <*> field

data UserDetails = UserDetails
  { userDetailsFirstName :: Text,
    userDetailsLastName :: Text,
    userDetailsEmails :: [Email],
    userDetailsPhoneNumbers :: [PhoneNumber],
    userDetailsAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance FromJSON UserDetails where
  parseJSON = withObject "UserDetails" $ \o ->
    UserDetails
      <$> o .: "first_name"
      <*> o .: "last_name"
      <*> o .: "emails"
      <*> o .: "phone_numbers"
      <*> o .: "addresses"

instance ToJSON UserDetails where
  toJSON (UserDetails firstName lastName emails phoneNumbers addresses) =
    object
      [ "first_name" .= firstName,
        "last_name" .= lastName,
        "emails" .= emails,
        "phone_numbers" .= phoneNumbers,
        "addresses" .= addresses
      ]