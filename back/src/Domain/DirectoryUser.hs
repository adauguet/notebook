module Domain.DirectoryUser where

import ClassyPrelude
import Data.Aeson
import Data.Time.Clock.POSIX
import Domain.Invite
import Domain.User

data DirectoryUser = DirectoryUser
  { fooId :: UserId,
    fooFirstName :: Text,
    fooLastName :: Text,
    fooStatus :: DirectoryUserStatus
  }

data DirectoryUserStatus
  = DirectoryUserStatusUser
  | DirectoryUserStatusInvitedUser SentInvite
  | DirectoryUserStatusInvitingUser ReceivedInvite
  | DirectoryUserStatusContact UTCTime

instance ToJSON DirectoryUser where
  toJSON (DirectoryUser uId firstName lastName status) =
    case status of
      DirectoryUserStatusUser ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName
          ]
      DirectoryUserStatusInvitedUser sentInvite ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "sent_invite" .= sentInvite
          ]
      DirectoryUserStatusInvitingUser receivedInvite ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "received_invite" .= receivedInvite
          ]
      DirectoryUserStatusContact since ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "since" .= utcTimeToPOSIXSeconds since
          ]
