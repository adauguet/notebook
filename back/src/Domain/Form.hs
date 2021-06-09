module Domain.Form where

import ClassyPrelude
import Data.Aeson
import Data.Time.Clock.POSIX
import Data.UUID
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Domain.Address
import Domain.User

-- FormId

newtype FormId = FormId Int deriving (Show, Eq, ToField, FromField, ToJSON)

instance FromRow FormId where
  fromRow = FormId <$> field

-- Form

data Form = Form
  { formId :: FormId,
    formOwner :: User,
    formUUID :: UUID,
    formTitle :: Text,
    formMessage :: Text,
    formCreatedAt :: UTCTime,
    formCount :: Int
  }

instance ToJSON Form where
  toJSON (Form fId owner uuid title message createdAt count) =
    object
      [ "id" .= fId,
        "owner" .= toJSON owner,
        "uuid" .= uuid,
        "title" .= title,
        "message" .= message,
        "created_at" .= utcTimeToPOSIXSeconds createdAt,
        "count" .= count
      ]

-- FormData

data FormData = FormData
  { formDataTitle :: Text,
    formDataMessage :: Text
  }

instance FromJSON FormData where
  parseJSON = withObject "Form" $ \o ->
    FormData <$> o .: "title" <*> o .: "message"

-- FormAnswer

data FormAnswer = FormAnswer
  { formAnswerName :: Text,
    formAnswerAddress :: Address,
    formAnswerCreatedAt :: UTCTime
  }
  deriving (Show)

instance FromRow FormAnswer where
  fromRow = FormAnswer <$> field <*> fromRow <*> field

instance ToJSON FormAnswer where
  toJSON (FormAnswer faName address createdAt) =
    object
      [ "name" .= faName,
        "address" .= address,
        "created_at" .= utcTimeToPOSIXSeconds createdAt
      ]

data FormAnswerData = FormAnswerData
  { formAnswerDataName :: Text,
    formAnswerDataAddress :: Address
  }
  deriving (Show)

instance FromJSON FormAnswerData where
  parseJSON = withObject "FormAnswerData" $ \o ->
    FormAnswerData
      <$> o .: "name"
      <*> o .: "address"
