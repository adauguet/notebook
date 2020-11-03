module Domain.Request where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromRow
import Domain.User

data Request = Request
  { requestRecipientId :: UserId,
    requestDate :: UTCTime,
    requestIsAccepted :: Bool
  }
  deriving (Show, Eq, Generic)

instance FromJSON Request where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON Request where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromRow Request where
  fromRow =
    Request
      <$> (fmap UserId field)
      <*> field
      <*> field
