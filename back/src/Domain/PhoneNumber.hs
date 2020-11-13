module Domain.PhoneNumber where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField

newtype PhoneNumber = PhoneNumber {rawPhoneNumber :: Text}
  deriving (Show, Eq, Ord, ToJSON, Generic, FromJSON)

instance FromRow PhoneNumber

instance ToField PhoneNumber where
  toField phoneNumber = Escape $ encodeUtf8 $ rawPhoneNumber phoneNumber