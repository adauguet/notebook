module Domain.UserId where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.ToField

newtype UserId = UserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

-- instance FromField UserId where
--   fromField f mdata = UserId <$> fromField f mdata