module Lib (main, runKatip) where

import ClassyPrelude hiding (Builder)
import Config
import Control.Exception.Safe
import Data.Composition
import qualified Domain.Service as D
import Domain.Types
import Katip
import Log
import qualified PostgreSQL.Auth as PG
import qualified PostgreSQL.Common as PG
import qualified PostgreSQL.Person as PG
import qualified PostgreSQL.RequestRepo as PG
import qualified PostgreSQL.User as PG
import qualified Redis.Common as RE
import qualified Redis.ResetTokenRepo as RE
import qualified Redis.SessionRepo as RE
import qualified Scotty.API as API
import qualified Scotty.Config as API
import qualified SendGrid as SG

type State = (PG.State, SG.Config, RE.State, API.Config)

newtype App a = App
  { unApp :: ReaderT State (KatipContextT IO) a
  }
  deriving (Applicative, Functor, Monad, MonadReader State, MonadIO, KatipContext, Katip, MonadCatch, MonadThrow)

instance AuthService App where
  register = D.register
  verifyEmail = D.verifyEmail
  login = D.login
  connect = D.connect
  deleteAccount = D.deleteAccount
  logout = D.logout
  forgotPassword = D.forgotPassword
  resetPassword = D.resetPassword
  getPersons = D.getPersons
  getUser = D.getUser
  createRequest = D.createRequest
  fetchAllRequestsSent = D.fetchAllRequestsSent
  fetchAllRequestsReceived = D.fetchAllRequestsReceived
  setRequestAccepted = D.setRequestAccepted
  setRequestDenied = D.setRequestDenied
  fetchAcceptedRequests = D.fetchAcceptedRequests

instance AuthRepo App where
  insertUser = PG.insertUser
  setEmailVerified = PG.setEmailVerified
  findUserByAuth = PG.findUserByAuth
  deleteAuth = PG.deleteAuth
  updatePassword = PG.updatePassword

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

instance UserRepo App where
  selectPersons = PG.selectPersons
  selectUser = PG.selectUser

instance RequestRepo App where
  insertRequest = PG.insertRequest
  getPendingSentRequests = PG.getPendingSentRequests
  getPendingReceivedRequests = PG.getPendingReceivedRequests
  updateRequestAccepted = PG.updateRequestAccepted
  updateRequestDenied = PG.updateRequestDenied
  getAcceptedRequests = PG.getAcceptedRequests

main :: IO ()
main = do
  config <- Config.read "conf.yaml"
  withKatip (configEnvironment config) $ \logEnvironment ->
    PG.withState (configPostgres config) $ \pgState -> do
      RE.withState $ \redisState -> do
        let state = (pgState, configSendGrid config, redisState, configScotty config)
        let runner = runKatipContextT logEnvironment () mempty . flip runReaderT state . unApp
        API.main (configScotty config) runner

runKatip :: IO ()
runKatip = withKatip "test" $ \le -> runKatipContextT le () mempty logSomething

logSomething :: (KatipContext m) => m ()
logSomething = do
  $(logTM) InfoS "Log in no namespace"
  $(logTM) WarningS "Log a warning"