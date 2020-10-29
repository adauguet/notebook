module Config where

import ClassyPrelude
import Data.Aeson
import qualified Data.Yaml as Y
import Katip
import qualified PostgreSQL.Config as PG
import qualified Scotty.Config as API
import qualified SendGrid as SG

data Config = Config
  { configScotty :: API.Config,
    configPostgres :: PG.Config,
    configSendGrid :: SG.Config,
    configEnvironment :: Environment
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o ->
    Config
      <$> o .: "scotty"
      <*> o .: "postgres"
      <*> o .: "sendgrid"
      <*> o .: "environment"

read :: String -> IO Config
read file = do
  content <- readFile file
  let parsedContent = Y.decodeEither' content
  case parsedContent of
    Left exception -> do
      putStrLn $ pack $ show exception
      error "Could not parse config file."
    Right config -> return config