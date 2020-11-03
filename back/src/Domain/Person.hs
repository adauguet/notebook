module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow
import Domain.User

data Person = Person
  { personId :: UserId,
    personFirstName :: String,
    personLastName :: String,
    personRequestedDate :: Maybe NominalDiffTime
  }
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON Person where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow Person where
  fromRow =
    Person
      <$> fmap UserId field
      <*> field
      <*> field
      <*> (fmap (fmap utcTimeToPOSIXSeconds) field)