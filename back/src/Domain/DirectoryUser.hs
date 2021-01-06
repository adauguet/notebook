module Domain.DirectoryUser where

import ClassyPrelude
import Data.Aeson
import Data.Time.Clock.POSIX
import Domain.Request
import Domain.User

data DirectoryUser = DirectoryUser
  { fooId :: UserId,
    fooFirstName :: Text,
    fooLastName :: Text,
    fooStatus :: DirectoryUserStatus
  }

data DirectoryUserStatus
  = DirectoryUserStatusUser
  | DirectoryUserStatusRequestedUser SentRequest
  | DirectoryUserStatusRequestingUser ReceivedRequest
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
      DirectoryUserStatusRequestedUser sentRequest ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "sent_request" .= sentRequest
          ]
      DirectoryUserStatusRequestingUser receivedRequest ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "received_request" .= receivedRequest
          ]
      DirectoryUserStatusContact since ->
        object
          [ "id" .= uId,
            "first_name" .= firstName,
            "last_name" .= lastName,
            "since" .= utcTimeToPOSIXSeconds since
          ]
