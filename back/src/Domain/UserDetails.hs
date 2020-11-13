module Domain.UserDetails where

import ClassyPrelude
import Data.Aeson
import Domain.Address
import Domain.Auth
import Domain.PhoneNumber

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