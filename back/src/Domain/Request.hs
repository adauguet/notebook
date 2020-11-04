module Domain.Request where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromRow

data Request = Request
  { requestId :: Int,
    requestFirstName :: Text,
    requestLastName :: Text,
    requestDate :: UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON Request where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON Request where
  toJSON (Request rId firstName lastName date) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "date" .= utcTimeToPOSIXSeconds date
      ]

instance FromRow Request where
  fromRow = Request <$> field <*> field <*> field <*> field