module PostgreSQL.Config (Config (..), connectionString) where

import ClassyPrelude
import Data.Aeson

data Config = Config
  { configHost :: String,
    configDatabaseName :: String,
    configUser :: String,
    configPort :: Int,
    configPassword :: String
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o ->
    Config
      <$> o .: "host"
      <*> o .: "database_name"
      <*> o .: "user"
      <*> o .: "port"
      <*> o .:? "password" .!= ""

connectionString :: Config -> ByteString
connectionString config =
  fromString . intercalate " " . fmap f $
    [ ("dbname", configDatabaseName config),
      ("host", configHost config),
      ("port", show $ configPort config),
      ("user", configUser config),
      ("password", configPassword config)
    ]
  where
    f (key, value) = key <> "=" <> "'" <> value <> "'"