module Config where

import ClassyPrelude
import Data.Aeson
import qualified Data.Yaml as Y
import qualified GoogleCloudStorage as GCS
import Katip
import qualified PostgreSQL.Config as PG
import qualified Postmark as PM
import qualified SMTP
import qualified Scotty.Config as API

data Config = Config
  { configScotty :: API.Config,
    configPostgres :: PG.Config,
    configSMTP :: SMTP.Config,
    configPostmark :: PM.Config,
    configEnvironment :: Environment,
    configGoogleCloudStorage :: GCS.Config
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o ->
    Config
      <$> o .: "scotty"
      <*> o .: "postgres"
      <*> o .: "smtp"
      <*> o .: "postmark"
      <*> o .: "environment"
      <*> o .: "google_cloud_storage"

read :: String -> IO Config
read file = do
  content <- readFile file
  let parsedContent = Y.decodeEither' content
  case parsedContent of
    Left exception -> do
      putStrLn $ tshow exception
      error "Could not parse config file."
    Right config -> return config