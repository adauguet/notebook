module Domain.Card.Data where

import ClassyPrelude
import Data.Aeson
import Domain.Address
import Domain.Auth
import Domain.PhoneNumber

data CardData = CardData
  { cardPrefix :: Text,
    cardGivenName :: Text,
    cardMiddleName :: Text,
    cardFamilyName :: Text,
    cardPreviousFamilyName :: Text,
    cardSuffix :: Text,
    cardNickname :: Text,
    cardPhoneNumbers :: [PhoneNumber],
    cardEmails :: [Email],
    cardAddresses :: [Address],
    cardNote :: Text
  } deriving (Show)

instance FromJSON CardData where
  parseJSON = withObject "CardData" $ \o ->
    CardData
      <$> o .: "prefix"
      <*> o .: "given_name"
      <*> o .: "middle_name"
      <*> o .: "family_name"
      <*> o .: "previous_family_name"
      <*> o .: "suffix"
      <*> o .: "nickname"
      <*> o .: "phone_numbers"
      <*> o .: "emails"
      <*> o .: "addresses"
      <*> o .: "note"

