module Domain.Name where

import ClassyPrelude
import Data.Aeson

data Name = Name
  { namePrefix :: Maybe Text
  , nameGivenName :: Text
  , nameMiddleName :: Maybe Text
  , nameFamilyName :: Text
  , namePreviousFamilyName :: Maybe Text
  , nameSuffix :: Maybe Text
  }

instance FromJSON Name where
  parseJSON = withObject "Name" $ \o ->
    Name
      <$> o .: "prefix"
      <*> o .: "given_name"
      <*> o .: "middle_name"
      <*> o .: "family_name"
      <*> o .: "previous_family_name"
      <*> o .: "suffix"
