module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Domain.Request
import Domain.User

data Person
  = PersonUser User
  | PersonContact UserDetails
  | PersonAskedUser RequestedUser
  | PersonAskingUser RequestingUser
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (PersonUser user) = toJSON user
  toJSON (PersonContact details) = toJSON details
  toJSON (PersonAskedUser sentRequest) = toJSON sentRequest
  toJSON (PersonAskingUser receivedRequest) = toJSON receivedRequest
