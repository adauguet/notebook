module Domain.Contact where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromRow
import Domain.UserId
import Domain.PhoneNumber
import Domain.Auth
import Domain.Address
import Database.PostgreSQL.Simple.Types
import Domain.Card

data Contact
  = ContactUser ContactUser
  | ContactCard Card
  deriving (Eq)

instance ToJSON Contact where
  toJSON contact =
    case contact of
      ContactUser contactUser ->
        object ["user" .= toJSON contactUser]
      ContactCard contactCard ->
        object ["card" .= toJSON contactCard]

data ContactUser = ContactUser'
  { contactUserId :: UserId,
    contactUserPrefix :: Maybe Text,
    contactUserGivenName :: Text,
    contactUserMiddleName :: Maybe Text,
    contactUserFamilyName :: Text,
    contactUserPreviousFamilyName :: Maybe Text,
    contactUserSuffix :: Maybe Text,
    contactUserAvatarURL :: Maybe Text,
    contactUserPhoneNumbers :: [PhoneNumber],
    contactUserEmails :: [Email],
    contactUserAddresses :: [Address]
  }
  deriving (Show, Eq)

instance FromRow ContactUser where
  fromRow =
    ContactUser'
      <$> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field
      <*> fmap fromPGArray field

instance ToJSON ContactUser where
  toJSON (ContactUser' uId prefix givenName middleName familyName previousFamilyName suffix avatarURL phoneNumbers emails addresses) =
    object
      [ "id" .= uId,
        "prefix" .= prefix,
        "given_name" .= givenName,
        "middle_name" .= middleName,
        "family_name" .= familyName,
        "previous_family_name" .= previousFamilyName,
        "suffix" .= suffix,
        "avatar_url" .= avatarURL,
        "phone_numbers" .= phoneNumbers,
        "emails" .= emails,
        "addresses" .= addresses
      ]

instance Ord Contact where
  compare (ContactUser (ContactUser' _ _ _ _ familyNameA _ _ _ _ _ _)) (ContactUser (ContactUser' _ _ _ _ familyNameB _ _ _ _ _ _)) = compare familyNameA familyNameB
  compare (ContactUser (ContactUser' _ _ _ _ familyNameA _ _ _ _ _ _)) (ContactCard (Card _ _ _ _ familyNameB _ _ _ _ _ _ _ _)) = compare familyNameA familyNameB
  compare (ContactCard (Card _ _ _ _ familyNameA _ _ _ _ _ _ _ _)) (ContactUser (ContactUser' _ _ _ _ familyNameB _ _ _ _ _ _)) = compare familyNameA familyNameB
  compare (ContactCard (Card _ _ _ _ familyNameA _ _ _ _ _ _ _ _)) (ContactCard (Card _ _ _ _ familyNameB _ _ _ _ _ _ _ _)) = compare familyNameA familyNameB