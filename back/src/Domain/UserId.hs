module Domain.UserId where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.ToField

newtype UserId = UserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

instance FromRow UserId where
  fromRow = UserId <$> field