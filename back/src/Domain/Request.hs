{-# LANGUAGE FlexibleInstances #-}

module Domain.Request where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromRow
import Domain.User

data Request = Request
  { requestSenderId :: UserId,
    requestRecipientId :: UserId
  }
  deriving (Show, Eq, Generic)

instance FromRow Request where
  fromRow = Request <$> field <*> field

data SentRequest = SentRequest
  { _sentRequestId :: Int,
    _sentRequestSentAt :: UTCTime
  }
  deriving (Show, Eq)

instance ToJSON SentRequest where
  toJSON (SentRequest iId sentAt) =
    object
      [ "id" .= iId,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

data ReceivedRequest = ReceivedRequest
  { _receivedRequestId :: Int,
    _receivedRequestReceivedAt :: UTCTime,
    _receivedRequestIgnoredAt :: Maybe UTCTime
  }
  deriving (Show, Eq)

instance ToJSON ReceivedRequest where
  toJSON (ReceivedRequest iId receivedAt ignoredAt) =
    object
      [ "id" .= iId,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "ignored_at" .= fmap utcTimeToPOSIXSeconds ignoredAt
      ]

data RequestedUser = RequestedUser
  { requestedUserId :: UserId,
    requestedUserFirstName :: Text,
    requestedUserLastName :: Text,
    requestedUserAvatarURL :: Maybe Text,
    requestedUserSentAt :: UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON RequestedUser where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON RequestedUser where
  toJSON (RequestedUser uId firstName lastName avatarURl sentAt) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURl,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

instance FromRow RequestedUser where
  fromRow = RequestedUser <$> field <*> field <*> field <*> field <*> field

optionalFields :: RowParser a -> RowParser (Maybe a)
optionalFields p = Just <$> p

data RequestingUser = RequestingUser
  { requestingUserId :: UserId,
    requestingUserFirstName :: Text,
    requestingUserLastName :: Text,
    requestingUserAvatarURL :: Maybe Text,
    requestingUserReceivedAt :: UTCTime,
    requestingUserIgnoredAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON RequestingUser where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON RequestingUser where
  toJSON (RequestingUser uId firstName lastName avatarURL receivedAt ignoredAt) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "avatar_url" .= avatarURL,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds ignoredAt
      ]

instance FromRow RequestingUser where
  fromRow = RequestingUser <$> field <*> field <*> field <*> field <*> field <*> field