module Domain.ContactDetails where

import ClassyPrelude
import Data.Aeson
import Domain.Address
import Domain.Auth
import Domain.PhoneNumber

data ContactDetails = ContactDetails
  { contactDetailsFirstName :: Text,
    contactDetailsLastName :: Text,
    contactDetailsEmails :: [Email],
    contactDetailsPhoneNumbers :: [PhoneNumber],
    contactDetailsAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance ToJSON ContactDetails where
  toJSON (ContactDetails firstName lastName emails phoneNumbers addresses) =
    object
      [ "first_name" .= firstName,
        "last_name" .= lastName,
        "emails" .= emails,
        "phone_numbers" .= phoneNumbers,
        "addresses" .= addresses
      ]
