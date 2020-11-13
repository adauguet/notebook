module Domain.Person where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Database.PostgreSQL.Simple.FromRow
import Domain.Request
import Domain.UserId

data Person = Person
  { personId :: UserId,
    personFirstName :: Text,
    personLastName :: Text,
    personRequest :: Maybe Request
  }
  deriving (Show, Eq, Generic)

instance ToJSON Person where
  toJSON (Person pId firstName lastName mRequest) =
    object
      [ "id" .= pId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "request" .= toJSON mRequest
      ]

instance FromJSON Person where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance FromRow Person where
  fromRow = do
    pId <- field
    firstName <- field
    lastName <- field
    mSRId <- field
    mSRSentAt <- field
    mSRAcceptedAt <- field
    mRRId <- field
    mRReceivedAt <- field
    mRRAcceptedAt <- field
    mRRDeniedAt <- field
    case (mSRId, mSRSentAt, mRRId, mRReceivedAt) of
      (Just rId, Just sentAt, Nothing, Nothing) ->
        let sentRequest = SentRequest rId firstName lastName sentAt mSRAcceptedAt
         in return $ Person pId firstName lastName (Just $ Sent sentRequest)
      (Nothing, Nothing, Just rId, Just receivedAt) ->
        let receivedRequest = ReceivedRequest rId firstName lastName receivedAt mRRDeniedAt mRRAcceptedAt
         in return $ Person pId firstName lastName (Just $ Received receivedRequest)
      _ ->
        return $ Person pId firstName lastName Nothing
