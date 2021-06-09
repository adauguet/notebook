module Domain.CurrentUserId where

import ClassyPrelude
import Data.Aeson
import Database.PostgreSQL.Simple.ToField
import Database.PostgreSQL.Simple.FromField
import Database.PostgreSQL.Simple.FromRow
import Domain.UserId

newtype CurrentUserId = CurrentUserId Int deriving (Show, Eq, ToJSON, FromJSON, ToField, FromField)

instance FromRow CurrentUserId where
  fromRow = CurrentUserId <$> field

toUserId :: CurrentUserId -> UserId
toUserId (CurrentUserId uId) = UserId uId