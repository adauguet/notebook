module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow
import Domain.User

data Person = Person
  { personId :: UserId,
    personFirstName :: String,
    personLastName :: String,
    personRequestSentAt :: Maybe UTCTime,
    personRequestReceivedAt :: Maybe UTCTime,
    personRequestAcceptedAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (Person pId firstName lastName mSentAt mReceivedAt mAcceptedAt) =
    object
      [ "id" .= pId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "request_sent_at" .= fmap utcTimeToPOSIXSeconds mSentAt,
        "request_received_at" .= fmap utcTimeToPOSIXSeconds mReceivedAt,
        "request_accepted_at" .= fmap utcTimeToPOSIXSeconds mAcceptedAt
      ]

instance FromJSON Person where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow Person where
  fromRow = Person <$> field <*> field <*> field <*> field <*> field <*> field