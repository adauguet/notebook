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

-- User

newtype UserId = UserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

instance FromRow UserId where
  fromRow = UserId <$> field

data User = User
  { userId :: UserId,
    userFirstName :: Text,
    userLastName :: Text,
    userAvatarURL :: Maybe Text,
    userEmail :: Email
  }
  deriving (Show, Eq, Generic)

instance ToJSON User where
  toJSON (User uId firstName lastName _ avatarURL) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL
      ]

instance FromRow User where
  fromRow = User <$> field <*> field <*> field <*> field <*> field

-- UserDetails

data UserDetails = UserDetails
  { userDetailsFirstName :: Text,
    userDetailsLastName :: Text,
    userDetailsAvatarURL :: Maybe Text,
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
      <*> o .: "avatar_url"
      <*> o .: "emails"
      <*> o .: "phone_numbers"
      <*> o .: "addresses"

instance ToJSON UserDetails where
  toJSON (UserDetails firstName lastName avatarURL emails phoneNumbers addresses) =
    object
      [ "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL,
        "emails" .= emails,
        "phone_numbers" .= phoneNumbers,
        "addresses" .= addresses
      ]

-- CurrentUser

type VerificationCode = Text

data CurrentUser = CurrentUser
  { currentUserId :: UserId,
    currentUserFirstName :: Text,
    currentUserLastName :: Text,
    currentUserAvatarURL :: Maybe Text,
    currentUserEmail :: Email,
    currentUserHashedPassword :: HashedPassword,
    currentUserSalt :: Salt,
    currentUserVerificationCode :: VerificationCode,
    currentUserIsEmailVerified :: Bool
  }
  deriving (Show, Eq, Generic)

instance FromRow CurrentUser where
  fromRow = CurrentUser <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

instance ToJSON CurrentUser where
  toJSON (CurrentUser uId firstName lastName avatarURL _ _ _ _ _) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL
      ]

-- Counters

data Counters = Counters
  { countersContactsCount :: Int,
    countersSentRequestsCount :: Int,
    countersReceivedRequestsCount :: Int
  }
  deriving (Show, Eq, Generic)

instance ToJSON Counters where
  toJSON = genericToJSON $ aesonPrefix snakeCase