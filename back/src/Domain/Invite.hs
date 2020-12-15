module Domain.Invite where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Domain.User

newtype InviteId = InviteId Int deriving (Show, Eq, ToJSON, FromJSON, FromField, ToField)

data Invite = Invite
  { inviteId :: InviteId,
    inviteSenderId :: UserId,
    inviteRecipientId :: UserId
  }
  deriving (Show, Eq, Generic)

instance FromRow Invite where
  fromRow = Invite <$> field <*> field <*> field

data SentInvite = SentInvite
  { sentInviteId :: Int,
    sentInviteFirstName :: Text,
    sentInviteLastName :: Text,
    sentInviteSentAt :: UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON SentInvite where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON SentInvite where
  toJSON (SentInvite rId firstName lastName sentAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

instance FromRow SentInvite where
  fromRow = SentInvite <$> field <*> field <*> field <*> field

data ReceivedInvite = ReceivedInvite
  { receivedInviteId :: Int,
    receivedInviteFirstName :: Text,
    receivedInviteLastName :: Text,
    receivedInviteReceivedAt :: UTCTime,
    receivedInviteIgnoredAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON ReceivedInvite where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON ReceivedInvite where
  toJSON (ReceivedInvite rId firstName lastName receivedAt ignoredAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds ignoredAt
      ]

instance FromRow ReceivedInvite where
  fromRow = ReceivedInvite <$> field <*> field <*> field <*> field <*> field
