{-# LANGUAGE FlexibleInstances #-}

module Domain.Invite where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromRow
import Domain.User

data Invite = Invite
  { inviteSenderId :: UserId,
    inviteRecipientId :: UserId
  }
  deriving (Show, Eq, Generic)

instance FromRow Invite where
  fromRow = Invite <$> field <*> field

data SentInvite = SentInvite
  { _sentInviteId :: Int,
    _sentInviteSentAt :: UTCTime
  }
  deriving (Show, Eq)

instance ToJSON SentInvite where
  toJSON (SentInvite iId sentAt) =
    object
      [ "id" .= iId,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

data ReceivedInvite = ReceivedInvite
  { _receivedInviteId :: Int,
    _receivedInviteReceivedAt :: UTCTime,
    _receivedInviteIgnoredAt :: Maybe UTCTime
  }
  deriving (Show, Eq)

instance ToJSON ReceivedInvite where
  toJSON (ReceivedInvite iId receivedAt ignoredAt) =
    object
      [ "id" .= iId,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "ignored_at" .= fmap utcTimeToPOSIXSeconds ignoredAt
      ]

data InvitedUser = InvitedUser
  { invitedUserId :: UserId,
    invitedUserFirstName :: Text,
    invitedUserLastName :: Text,
    invitedUserSentAt :: UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON InvitedUser where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON InvitedUser where
  toJSON (InvitedUser uId firstName lastName sentAt) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

instance FromRow InvitedUser where
  fromRow = InvitedUser <$> field <*> field <*> field <*> field

optionalFields :: RowParser a -> RowParser (Maybe a)
optionalFields p = Just <$> p

data InvitingUser = InvitingUser
  { invitingUserId :: UserId,
    invitingUserFirstName :: Text,
    invitingUserLastName :: Text,
    invitingUserReceivedAt :: UTCTime,
    invitingUserIgnoredAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON InvitingUser where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON InvitingUser where
  toJSON (InvitingUser uId firstName lastName receivedAt ignoredAt) =
    object
      [ "id" .= uId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds ignoredAt
      ]

instance FromRow InvitingUser where
  fromRow = InvitingUser <$> field <*> field <*> field <*> field <*> field