module Config where

import ClassyPrelude
import Data.Aeson
import qualified Data.Yaml as Y
import qualified PostgreSQL.Config as PG
import qualified Scotty.Config as API
import qualified SendGrid.Config as SG

data Config = Config
  { configScotty :: API.Config,
    configPostgres :: PG.Config,
    configSendGrid :: SG.Config
  }
  deriving (Generic)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o ->
    Config
      <$> o .: "scotty"
      <*> o .: "postgres"
      <*> o .: "sendgrid"

read :: String -> IO Config
read file = do
  content <- readFile file
  let parsedContent = Y.decodeEither' content
  case parsedContent of
    Left exception -> do
      putStrLn $ pack $ show exception
      error "Could not parse config file."
    Right config -> return config