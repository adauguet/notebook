module Domain.User where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromRow
import Domain.Auth
import Domain.UserId

-- User

data User = User
  { userId :: UserId,
    userPrefix :: Maybe Text,
    userGivenName :: Text,
    userMiddleName :: Maybe Text,
    userFamilyName :: Text,
    userPreviousFamilyName :: Maybe Text,
    userSuffix :: Maybe Text,
    userAvatarURL :: Maybe Text,
    userEmail :: Email
  }
  deriving (Show, Eq, Generic)

instance ToJSON User where
  toJSON (User uId prefix givenName middleName familyName previousFamilyName suffix _ avatarURL) =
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

instance FromRow User where
  fromRow =
    User
      <$> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field
        <*> field

userFullName :: User -> Text
userFullName (User _ prefix givenName middleName familyName _ suffix _ _) =
  unwords $ filter (/= "") $ catMaybes [prefix, Just givenName, middleName, Just familyName, suffix]