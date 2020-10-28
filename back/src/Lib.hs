module Lib (main) where

import ClassyPrelude
import Config
import Data.Composition
import qualified Domain.Service as D
import Domain.Types
import qualified PostgreSQL.Main as PG
import qualified Redis.Main as RE
import qualified Scotty.API as API
import qualified Scotty.Config as API
import qualified SendGrid as SG

type State = (PG.State, SG.Config, RE.State, API.Config)

newtype App a = App
  { unApp :: ReaderT State IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader State, MonadIO)

instance AuthRepo App where
  addAuth = PG.addAuth
  setEmailVerified = PG.setEmailVerified
  findUserByAuth = PG.findUserByAuth
  deleteAuth = PG.deleteAuth
  updatePassword = PG.updatePassword

instance AuthService App where
  register = D.register
  verifyEmail = D.verifyEmail
  login = D.login
  connect = D.connect
  deleteAccount = D.deleteAccount
  logout = D.logout
  forgotPassword = D.forgotPassword
  resetPassword = D.resetPassword

instance EmailNotifier App where
  notifyEmailVerification = SG.send .: SG.verificationEmail
  notifyPasswordReset = SG.send .: SG.resetPasswordEmail

instance SessionRepo App where
  newSession = RE.newSession
  isSessionValid = RE.isSessionValid
  deleteSession = RE.deleteSession

instance ResetPasswordRepo App where
  newResetToken = RE.newResetToken
  checkResetToken = RE.checkResetToken
  deleteResetToken = RE.deleteResetToken

main :: IO ()
main = do
  config <- Config.read "conf.yaml"
  PG.withState (configPostgres config) $ \pgState -> do
    RE.withState $ \redisState -> do
      let state = (pgState, configSendGrid config, redisState, configScotty config)
      let runner = flip runReaderT state . unApp
      API.main (configScotty config) runner