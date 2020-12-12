module PostgreSQL.Config (Config (..)) where

import ClassyPrelude
import Data.Aeson

data Config = Config
  { configDatabaseName :: String,
    configUser :: String,
    configPassword :: String
  }
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o ->
    Config
      <$> o .: "dbname"
      <*> o .: "user"
      <*> o .:? "password" .!= ""