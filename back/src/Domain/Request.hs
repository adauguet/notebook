module Domain.Request where

import ClassyPrelude
import Control.Monad.Fail
import Data.Aeson
import Data.Aeson.Casing
import Data.Time.Clock.POSIX
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow

-- Request

data Request = Request
  { requestId :: RequestId,
    requestFirstName :: Text,
    requestLastName :: Text,
    requestCreatedAt :: UTCTime,
    requestAcceptedAt :: Maybe UTCTime,
    requestDeniedAt :: Maybe UTCTime
  }
  deriving (Show, Eq, Generic)

instance FromJSON Request where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

instance ToJSON Request where
  toJSON (Request rId firstName lastName createdAt acceptedAt deniedAt) =
    object
      [ "id" .= rId,
        "first_name" .= firstName,
        "last_name" .= lastName,
        "created_at" .= utcTimeToPOSIXSeconds createdAt,
        "accepted_at" .= fmap utcTimeToPOSIXSeconds acceptedAt,
        "denied_at" .= fmap utcTimeToPOSIXSeconds deniedAt
      ]

instance FromRow Request where
  fromRow =
    Request <$> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field

-- RequestStatus

-- data RequestStatus
--   = RequestStatusPending
--   | RequestStatusDenied
--   | RequestStatusAccepted
--   deriving (Show, Eq, Generic)

-- instance FromJSON RequestStatus where
--   parseJSON = withText "RequestStatus" $ \text ->
--     case text of
--       "pending" -> return RequestStatusPending
--       "denied" -> return RequestStatusDenied
--       "accepted" -> return RequestStatusAccepted
--       other -> fail $ "Could not parse invalid value: " ++ unpack other

-- instance ToJSON RequestStatus where
--   toJSON status =
--     case status of
--       RequestStatusPending -> "pending"
--       RequestStatusDenied -> "denied"
--       RequestStatusAccepted -> "accepted"

-- instance FromField RequestStatus where
--   fromField f mdata
--     | mdata == Nothing = returnError UnexpectedNull f ""
--     | mdata == Just "pending" = pure RequestStatusPending
--     | mdata == Just "denied" = pure RequestStatusDenied
--     | mdata == Just "accepted" = pure RequestStatusAccepted
--     | otherwise = returnError ConversionFailed f ""

-- RequestId

newtype RequestId = RequestId Int deriving (Show, Eq, ToJSON, FromJSON)

instance FromField RequestId where
  fromField f mdata = RequestId <$> fromField f mdata
