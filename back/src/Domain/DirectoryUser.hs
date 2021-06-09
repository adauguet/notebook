module Domain.DirectoryUser where

import ClassyPrelude
import Data.Aeson
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromRow
import Domain.Request
import Domain.UserId

data DirectoryUser2 = DirectoryUser2
  { _directoryUserId :: UserId,
    _directoryUserPrefix :: Maybe Text,
    _directoryUserGivenName :: Text,
    _directoryUserMiddleName :: Maybe Text,
    _directoryUserFamilyName :: Text,
    _directoryUserPreviousFamilyName :: Maybe Text,
    _directoryUserSuffix :: Maybe Text,
    _directoryUserAvatarURL :: Maybe Text
  }

instance ToJSON DirectoryUser2 where
  toJSON (DirectoryUser2 uId prefix givenName middleName familyName previousFamilyName suffix avatarURL) =
    object
      [ "id" .= uId,
        "prefix" .= prefix,
        "given_name" .= givenName,
        "middle_name" .= middleName,
        "family_name" .= familyName,
        "previous_family_name" .= previousFamilyName,
        "suffix" .= suffix,
        "avatar_url" .= avatarURL
      ]

instance FromRow DirectoryUser2 where
  fromRow =
    DirectoryUser2
      <$> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field

data DirectoryUser = DirectoryUser
  { fooId :: UserId,
    fooPrefix :: Maybe Text,
    fooGivenName :: Text,
    fooMiddleName :: Maybe Text,
    fooFamilyName :: Text,
    fooPreviousFamilyName :: Maybe Text,
    fooSuffix :: Maybe Text,
    fooAvatarURL :: Maybe Text,
    fooStatus :: DirectoryUserStatus
  }

data DirectoryUserStatus
  = DirectoryUserStatusUser
  | DirectoryUserStatusRequestedUser SentRequest
  | DirectoryUserStatusRequestingUser ReceivedRequest
  | DirectoryUserStatusContact UTCTime

instance ToJSON DirectoryUser where
  toJSON (DirectoryUser uId prefix givenName middleName familyName previousFamilyName suffix avatarURL status) =
    case status of
      DirectoryUserStatusUser ->
        object
          [ "id" .= uId,
            "prefix" .= prefix,
            "given_name" .= givenName,
            "middle_name" .= middleName,
            "family_name" .= familyName,
            "previous_family_name" .= previousFamilyName,
            "suffix" .= suffix,
            "avatar_url" .= avatarURL
          ]
      DirectoryUserStatusRequestedUser sentRequest ->
        object
          [ "id" .= uId,
            "prefix" .= prefix,
            "given_name" .= givenName,
            "middle_name" .= middleName,
            "family_name" .= familyName,
            "previous_family_name" .= previousFamilyName,
            "suffix" .= suffix,
            "avatar_url" .= avatarURL,
            "sent_request" .= sentRequest
          ]
      DirectoryUserStatusRequestingUser receivedRequest ->
        object
          [ "id" .= uId,
            "prefix" .= prefix,
            "given_name" .= givenName,
            "middle_name" .= middleName,
            "family_name" .= familyName,
            "previous_family_name" .= previousFamilyName,
            "suffix" .= suffix,
            "avatar_url" .= avatarURL,
            "received_request" .= receivedRequest
          ]
      DirectoryUserStatusContact since ->
        object
          [ "id" .= uId,
            "prefix" .= prefix,
            "given_name" .= givenName,
            "middle_name" .= middleName,
            "family_name" .= familyName,
            "previous_family_name" .= previousFamilyName,
            "suffix" .= suffix,
            "avatar_url" .= avatarURL,
            "since" .= utcTimeToPOSIXSeconds since
          ]
