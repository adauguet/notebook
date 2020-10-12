module Config where

import ClassyPrelude
import Data.Aeson
import qualified Data.Yaml as Y
import qualified PostgreSQL as PG

data Config = Config
  { configPort :: Int,
    configPG :: PG.Config
  }
  deriving (Generic)

instance FromJSON Config

read :: String -> IO Config
read file = do
  content <- readFile file
  let parsedContent = Y.decodeEither' content
  case parsedContent of
    Left exception -> do
      putStrLn $ pack $ show exception
      error "Could not parse config file."
    Right config -> return config