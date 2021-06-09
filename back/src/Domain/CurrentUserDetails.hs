module Domain.CurrentUserDetails where

import ClassyPrelude
import Data.Aeson
import Domain.Address
import Domain.Auth
import Domain.PhoneNumber
import Domain.CurrentUserId

data CurrentUserDetails = CurrentUserDetails
  { userDetailsId :: CurrentUserId,
    userDetailsPrefix :: Maybe Text,
    userDetailsGivenName :: Text,
    userDetailsMiddleName :: Maybe Text,
    userDetailsFamilyName :: Text,
    userDetailsPreviousFamilyName :: Maybe Text,
    userDetailsSuffix :: Maybe Text,
    userDetailsAvatarURL :: Maybe Text,
    userHasCompletedOnboarding :: Bool,
    userDetailsPhoneNumbers :: [PhoneNumber],
    userDetailsEmails :: [Email],
    userDetailsAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance ToJSON CurrentUserDetails where
  toJSON (CurrentUserDetails uId prefix givenName middleName familyName previousFamilyName suffix avatarURL hasCompletedOnboarding phoneNumbers emails addresses) =
    object
      [ "id" .= uId,
        "prefix" .= prefix,
        "given_name" .= givenName,
        "middle_name" .= middleName,
        "family_name" .= familyName,
        "previous_family_name" .= previousFamilyName,
        "suffix" .= suffix,
        "avatar_url" .= avatarURL,
        "has_completed_onboarding" .= hasCompletedOnboarding,
        "phone_numbers" .= phoneNumbers,
        "emails" .= emails,
        "addresses" .= addresses
      ]

instance FromJSON CurrentUserDetails where
  parseJSON = withObject "CurrentUserDetails" $ \o ->
    CurrentUserDetails
      <$> o .: "id"
      <*> o .: "prefix"
      <*> o .: "given_name"
      <*> o .: "middle_name"
      <*> o .: "family_name"
      <*> o .: "previous_family_name"
      <*> o .: "suffix"
      <*> o .: "avatar_url"
      <*> o .: "has_completed_onboarding"
      <*> o .: "phone_numbers"
      <*> o .: "emails"
      <*> o .: "addresses"


data CurrentUserDetailsData = CurrentUserDetailsData
  { userDetailsDataPrefix :: Maybe Text,
    userDetailsDataGivenName :: Text,
    userDetailsDataMiddleName :: Maybe Text,
    userDetailsDataFamilyName :: Text,
    userDetailsDataPreviousFamilyName :: Maybe Text,
    userDetailsDataSuffix :: Maybe Text,
    userDetailsDataAvatarURL :: Maybe Text,
    userDetailsDataPhoneNumbers :: [PhoneNumber],
    userDetailsDataEmails :: [Email],
    userDetailsDataAddresses :: [Address]
  }
  deriving (Show, Eq, Generic)

instance FromJSON CurrentUserDetailsData where
  parseJSON = withObject "CurrentUserDetailsData" $ \o ->
    CurrentUserDetailsData
      <$> o .: "prefix"
      <*> o .: "given_name"
      <*> o .: "middle_name"
      <*> o .: "family_name"
      <*> o .: "previous_family_name"
      <*> o .: "suffix"
      <*> o .: "avatar_url"
      <*> o .: "phone_numbers"
      <*> o .: "emails"
      <*> o .: "addresses"
