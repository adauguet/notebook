module Domain.Card where

import ClassyPrelude
import Domain.PhoneNumber
import Domain.Auth
import Domain.Address
import Database.PostgreSQL.Simple.ToField
import Database.PostgreSQL.Simple.FromField
import Data.Aeson

newtype CardId = CardId Int deriving (Show, Eq, ToField, FromField, ToJSON)

data Card = Card
  { contactCardId :: CardId,
    contactCardPrefix :: Text,
    contactCardGivenName :: Text,
    contactCardMiddleName :: Text,
    contactCardFamilyName :: Text,
    contactCardPreviousFamilyName :: Text,
    contactCardSuffix :: Text,
    contactCardNickname :: Text,
    contactCardPhoneNumbers :: [PhoneNumber],
    contactCardEmails :: [Email],
    contactCardAddresses :: [Address],
    contactCardNote :: Text,
    contactCardImageURL :: Maybe Text
  }
  deriving (Eq)

instance ToJSON Card where
  toJSON (Card uId prefix givenName middleName familyName previousFamilyName suffix nickname phoneNumbers emails addresses note imageURL) =
    object
      [ "id" .= uId,
        "prefix" .= prefix,
        "given_name" .= givenName,
        "middle_name" .= middleName,
        "family_name" .= familyName,
        "previous_family_name" .= previousFamilyName,
        "suffix" .= suffix,
        "nickname" .= nickname,
        "phone_numbers" .= phoneNumbers,
        "emails" .= emails,
        "addresses" .= addresses,
        "note" .= note,
        "image_url" .= imageURL
      ]
