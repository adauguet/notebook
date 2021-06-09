module Domain.Counters where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing

data Counters = Counters
  { countersContactsCount :: Int,
    countersSentRequestsCount :: Int,
    countersReceivedRequestsCount :: Int
  }
  deriving (Show, Eq, Generic)

instance ToJSON Counters where
  toJSON = genericToJSON $ aesonPrefix snakeCase