module SendGrid.Config where

import ClassyPrelude
import Data.Aeson
import Data.Aeson.Casing
import Network.Mail.SMTP
import Network.Socket

data Config = Config
  { configServer :: HostName,
    configPort :: Integer,
    configUsername :: UserName,
    configApiKey :: Password
  }
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase