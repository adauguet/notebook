module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Domain.Request
import Domain.User
import Domain.Contact

data Person
  = PersonUser User
  | PersonContact ContactUser
  | PersonAskedUser RequestedUser
  | PersonAskingUser RequestingUser
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (PersonUser user) = toJSON user
  toJSON (PersonContact contact) = toJSON contact
  toJSON (PersonAskedUser sentRequest) = toJSON sentRequest
  toJSON (PersonAskingUser receivedRequest) = toJSON receivedRequest