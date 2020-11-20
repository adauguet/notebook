module Domain.SessionId where

import ClassyPrelude
import Data.Aeson

newtype SessionId = SessionId Text deriving (Show, Eq, ToJSON)
