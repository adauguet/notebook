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
    personRequestedDate :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (Person pId firstName lastName requestDate) =
    object
      [ "id" .= pId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "requested_date" .= fmap utcTimeToPOSIXSeconds requestDate
      ]

instance FromJSON Person where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow Person where
  fromRow = Person <$> field <*> field <*> field <*> field