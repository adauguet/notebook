module Domain.Request where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField

newtype RequestId = RequestId Int deriving (Show, Eq, ToJSON, FromJSON, FromField, ToField)

data SentRequest = SentRequest
  { sentRequestId :: Int,
    sentRequestFirstName :: Text,
    sentRequestLastName :: Text,
    sentRequestSentAt :: UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON SentRequest where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON SentRequest where
  toJSON (SentRequest rId firstName lastName sentAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt
      ]

instance FromRow SentRequest where
  fromRow = SentRequest <$> field <*> field <*> field <*> field

data ReceivedRequest = ReceivedRequest
  { receivedRequestId :: Int,
    receivedRequestFirstName :: Text,
    receivedRequestLastName :: Text,
    receivedRequestReceivedAt :: UTCTime,
    receivedRequestDeniedAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON ReceivedRequest where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON ReceivedRequest where
  toJSON (ReceivedRequest rId firstName lastName receivedAt deniedAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds deniedAt
      ]

instance FromRow ReceivedRequest where
  fromRow = ReceivedRequest <$> field <*> field <*> field <*> field <*> field
