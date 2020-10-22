module Scotty.Config where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing

data Config = Config
  { configPort :: Int,
    configSecure :: Bool
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase