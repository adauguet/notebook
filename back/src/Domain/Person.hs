module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Domain.User

data Person
  = PersonUser User
  | PersonContactDetails UserDetails
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (PersonUser user) = toJSON user
  toJSON (PersonContactDetails details) = toJSON details