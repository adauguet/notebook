module Lib (someFunc) where

import ClassyPrelude
import Config
import qualified Domain.Service as D
import Domain.Types
import qualified PostgreSQL.Main as PG
import qualified Redis.Main as RE
import qualified Scotty.API as API
import qualified Scotty.Config as API
import qualified SendGrid.Config as SG
import qualified SendGrid.Main as SG

type State = (PG.State, SG.Config, RE.State, API.Config)

newtype App a = App
  { unApp :: ReaderT State IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader State, MonadIO)

instance D.AuthRepo App where
  addAuth = PG.addAuth
  setEmailVerified = PG.setEmailVerified
  findUserByAuth = PG.findUserByAuth

instance AuthService App where
  register = D.register
  verifyEmail = D.verifyEmail
  login = D.login
  connect = D.connect

instance D.EmailVerificationNotif App where
  notifyEmailVerification = SG.sendVerificationEmail

instance D.SessionRepo App where
  newSession = RE.newSession
  isSessionValid = RE.isSessionValid

someFunc :: IO ()
someFunc = do
  config <- Config.read "conf.yaml"
  PG.withState (configPostgres config) $ \pgState -> do
    RE.withState $ \redisState -> do
      let state = (pgState, configSendGrid config, redisState, configScotty config)
      let runner = flip runReaderT state . unApp
      API.main (configScotty config) runner