module Domain.Request where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow

newtype RequestId = RequestId Int deriving (Show, Eq, ToJSON, FromJSON)

instance FromField RequestId where
  fromField f mdata = RequestId <$> fromField f mdata

data Request
  = Sent SentRequest
  | Received ReceivedRequest
  deriving (Show, Eq, Generic)

instance FromJSON Request

instance ToJSON Request where
  toJSON (Sent sentRequest) = toJSON sentRequest
  toJSON (Received receivedRequest) = toJSON receivedRequest

-- instance FromRow Request where
--   fromRow = Request <$> field <*> field <*> field <*> field <*> field

data SentRequest = SentRequest
  { sentRequestId :: Int,
    sentRequestFirstName :: Text,
    sentRequestLastName :: Text,
    sentRequestSentAt :: UTCTime,
    sentRequestAcceptedAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON SentRequest where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON SentRequest where
  toJSON (SentRequest rId firstName lastName sentAt acceptedAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "sent_at" .= utcTimeToPOSIXSeconds sentAt,
        "accepted_at" .= fmap utcTimeToPOSIXSeconds acceptedAt
      ]

instance FromRow SentRequest where
  fromRow = SentRequest <$> field <*> field <*> field <*> field <*> field

data ReceivedRequest = ReceivedRequest
  { receivedRequestId :: Int,
    receivedRequestFirstName :: Text,
    receivedRequestLastName :: Text,
    receivedRequestReceivedAt :: UTCTime,
    receivedRequestDeniedAt :: Maybe UTCTime,
    receivedRequestAcceptedAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON ReceivedRequest where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON ReceivedRequest where
  toJSON (ReceivedRequest rId firstName lastName receivedAt deniedAt acceptedAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "received_at" .= utcTimeToPOSIXSeconds receivedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds deniedAt,
        "accepted_at" .= fmap utcTimeToPOSIXSeconds acceptedAt
      ]

instance FromRow ReceivedRequest where
  fromRow = ReceivedRequest <$> field <*> field <*> field <*> field <*> field <*> field
