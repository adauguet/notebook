module Domain.Auth where

import ClassyPrelude
import Control.Monad
import Data.Aeson
import Data.Aeson.Casing
import Data.Aeson.Types (Parser, prependFailure, typeMismatch)
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField
import Database.PostgreSQL.Simple.TypeInfo.Static
import Text.Regex.PCRE.Heavy

data Auth = Auth
  { authEmail :: Email,
    authPassword :: Password
  }
  deriving (Show, Eq, Generic)

instance ToJSON Auth where
  toJSON = genericToJSON $ aesonPrefix snakeCase

instance FromJSON Auth where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

newtype Email = Email {rawEmail :: Text}
  deriving (Show, Eq, Ord, ToJSON, Generic)

instance FromRow Email

instance FromField Email where
  fromField f mdata =
    if typeOid f /= typoid text
      then returnError Incompatible f "should be text"
      else case fmap decodeUtf8 mdata of
        Nothing ->
          returnError UnexpectedNull f ""
        Just t ->
          case mkEmail t of
            Left _ ->
              returnError ConversionFailed f $ "could not make email from: " <> unpack t
            Right email ->
              return email

instance ToField Email where
  toField email = Escape $ encodeUtf8 $ rawEmail email

instance FromJSON Email where
  parseJSON (String s) = withSmartConstructor mkEmail s
  parseJSON invalid = prependFailure "parsing Email failed, " (typeMismatch "String" invalid)

mkEmail :: Text -> Either Text Email
mkEmail val =
  if val =~ [re|^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$|]
    then Right $ Email val
    else Left "Not a valid email"

newtype Password = Password {rawPassword :: Text} deriving (Show, Eq, ToJSON)

instance FromJSON Password where
  parseJSON (String s) = withSmartConstructor mkPassword s
  parseJSON invalid = prependFailure "parsing Password failed, " (typeMismatch "String" invalid)

mkPassword :: Text -> Either Text Password
mkPassword val =
  if length val >= 8
    then Right $ Password val
    else Left "Password should be at least 8 characters"

-- Helpers

withSmartConstructor :: (a -> Either Text b) -> a -> Parser b
withSmartConstructor constructor a =
  case constructor a of
    Left errs -> fail $ unpack errs
    Right val -> return val

newtype HashedPassword = HashedPassword ByteString
  deriving (Show, Eq, Generic, FromField)

instance ToField HashedPassword where
  toField (HashedPassword hashedPassword) = EscapeByteA hashedPassword

newtype Salt = Salt ByteString
  deriving (Show, Eq, Generic, FromField)

instance ToField Salt where
  toField (Salt salt) = EscapeByteA salt
