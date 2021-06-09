module Domain.PhoneNumber where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.TypeInfo.Static

newtype PhoneNumber = PhoneNumber {rawPhoneNumber :: Text}
  deriving (Show, Eq, Ord, ToJSON, Generic, FromJSON)

instance FromRow PhoneNumber where
  fromRow = PhoneNumber <$> field

instance ToField PhoneNumber where
  toField phoneNumber = Escape $ encodeUtf8 $ rawPhoneNumber phoneNumber

instance FromField PhoneNumber where
  fromField f mdata =
    if typeOid f /= typoid text
      then returnError Incompatible f "should be text"
      else case fmap decodeUtf8 mdata of
        Nothing ->
          returnError UnexpectedNull f ""
        Just t ->
          return $ PhoneNumber t
