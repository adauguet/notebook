module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Domain.Invite
import Domain.User

data Person
  = PersonUser User
  | PersonContact UserDetails
  | PersonAskedUser InvitedUser
  | PersonAskingUser InvitingUser
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (PersonUser user) = toJSON user
  toJSON (PersonContact details) = toJSON details
  toJSON (PersonAskedUser sentInvite) = toJSON sentInvite
  toJSON (PersonAskingUser receivedInvite) = toJSON receivedInvite
