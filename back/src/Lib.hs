module Lib (someFunc) where

import API
import ClassyPrelude
import Config
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import qualified PostgreSQL.Main as PG

newtype App a = App {unApp :: ReaderT Connection IO a}
  deriving (Applicative, Functor, Monad, MonadReader Connection, MonadIO)

instance D.AuthService App where
  register = PG.register

someFunc :: IO ()
someFunc = do
  config <- Config.read "conf.yaml"
  PG.withState (configPostgres config) $ \connection -> do
    let runner = flip runReaderT connection . unApp
    API.main (configPort config) runner