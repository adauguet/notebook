module Domain.DirectoryUser where

import ClassyPrelude
import Data.Aeson
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromRow
import Domain.Request
import Domain.User

data DirectoryUser2 = DirectoryUser2
  { _directoryUserId :: UserId,
    _directoryUserFirstName :: Text,
    _directoryUserLastName :: Text,
    _directoryUserAvatarURL :: Maybe Text
  }

instance ToJSON DirectoryUser2 where
  toJSON (DirectoryUser2 uId firstName lastName avatarURL) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL
      ]

instance FromRow DirectoryUser2 where
  fromRow = DirectoryUser2 <$> field <*> field <*> field <*> field

data DirectoryUser = DirectoryUser
  { fooId :: UserId,
    fooFirstName :: Text,
    fooLastName :: Text,
    fooAvatarURL :: Maybe Text,
    fooStatus :: DirectoryUserStatus
  }

data DirectoryUserStatus
  = DirectoryUserStatusUser
  | DirectoryUserStatusRequestedUser SentRequest
  | DirectoryUserStatusRequestingUser ReceivedRequest
  | DirectoryUserStatusContact UTCTime

instance ToJSON DirectoryUser where
  toJSON (DirectoryUser uId firstName lastName avatarURL status) =
    case status of
      DirectoryUserStatusUser ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "avatar_url" .= avatarURL
          ]
      DirectoryUserStatusRequestedUser sentRequest ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "avatar_url" .= avatarURL,
            "sent_request" .= sentRequest
          ]
      DirectoryUserStatusRequestingUser receivedRequest ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "avatar_url" .= avatarURL,
            "received_request" .= receivedRequest
          ]
      DirectoryUserStatusContact since ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "avatar_url" .= avatarURL,
            "since" .= utcTimeToPOSIXSeconds since
          ]
