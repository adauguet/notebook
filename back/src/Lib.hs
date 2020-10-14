module Lib (someFunc) where

import API
import ClassyPrelude
import Config
import Database.PostgreSQL.Simple
import Domain.Auth
import qualified Domain.Service as D
import qualified PostgreSQL.Main as PG
import qualified SendGrid.Config as SG
import qualified SendGrid.Main as SG

type State = (Connection, SG.Config)

newtype App a = App {unApp :: ReaderT State IO a}
  deriving (Applicative, Functor, Monad, MonadReader State, MonadIO)

instance D.AuthRepo App where
  addAuth = PG.addAuth
  setEmailVerified = PG.setEmailVerified

instance AuthService App where
  register = D.register
  verifyEmail = D.verifyEmail

instance D.EmailVerificationNotif App where
  notifyEmailVerification = SG.sendVerificationEmail

someFunc :: IO ()
someFunc = do
  config <- Config.read "conf.yaml"
  PG.withState (configPostgres config) $ \connection -> do
    let state = (connection, configSendGrid config)
    let runner = flip runReaderT state . unApp
    API.main (configPort config) runner