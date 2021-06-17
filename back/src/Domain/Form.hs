module Domain.Form where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Types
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

-- FormAnswerData

data FormAnswerData = FormAnswerData
  { formAnswerDataSituation :: Situation,
    formAnswerDataLastName :: Text,
    formAnswerDataAddress :: Address
  }
  deriving (Show)

instance FromJSON FormAnswerData where
  parseJSON = withObject "FormAnswerData" $ \o ->
    FormAnswerData
      <$> parseSituation o
      <*> o .: "last_name"
      <*> o .: "address"

-- FormAnswerRow

data FormAnswerRow = FormAnswerRow
  { formAnswerRowFirstName :: Text,
    formAnswerRowFirstName2 :: Maybe Text,
    formAnswerRowLastName :: Text,
    formAnswerRowAddress :: Address,
    formAnswerRowCreatedAt :: UTCTime
  }
  deriving (Show)

instance FromRow FormAnswerRow where
  fromRow = FormAnswerRow <$> field <*> field <*> field <*> fromRow <*> field

-- Situation

data Situation
  = Single Text
  | Couple Text Text
  deriving (Show)

instance FromJSON Situation where
  parseJSON = withObject "Situation" parseSituation

parseSituation :: Object -> Parser Situation
parseSituation o =
  asum
    [ Single <$> o .: "first_name",
      Couple <$> o .: "first_name1" <*> o .: "first_name2"
    ]

-- FormAnswer

data FormAnswer = FormAnswer
  { formAnswerSituation :: Situation,
    formAnswerLastName :: Text,
    formAnswerAddress :: Address,
    formAnswerCreatedAt :: UTCTime
  }

formAnswerFromRow :: FormAnswerRow -> FormAnswer
formAnswerFromRow (FormAnswerRow firstName1 mFirstName2 lastName address createdAt) =
  case mFirstName2 of
    Just firstName2 ->
      FormAnswer (Couple firstName1 firstName2) lastName address createdAt
    Nothing ->
      FormAnswer (Single firstName1) lastName address createdAt

instance ToJSON FormAnswer where
  toJSON (FormAnswer situation lastName address createdAt) =
    case situation of
      Single firstName ->
        object
          [ "first_name" .= firstName,
            "last_name" .= lastName,
            "address" .= address,
            "created_at" .= utcTimeToPOSIXSeconds createdAt
          ]
      Couple firstName1 firstName2 ->
        object
          [ "first_name1" .= firstName1,
            "first_name2" .= firstName2,
            "last_name" .= lastName,
            "address" .= address,
            "created_at" .= utcTimeToPOSIXSeconds createdAt
          ]