module Lib (main) where

import ClassyPrelude hiding (Builder)
import Config
import Control.Exception.Safe
import qualified Crypto as C
import qualified Domain.Service as D
import Domain.Types
import qualified GoogleCloudStorage as GCS
import Katip
import Log
import qualified PostgreSQL.Main as PG
import qualified Postmark as PM
import qualified Redis.Common as RE
import qualified Redis.ResetTokenRepo as RE
import qualified Redis.SessionRepo as RE
import qualified SMTP
import qualified Scotty.API as API
import qualified Scotty.Config as API
import qualified Servant.API as SAPI

type State = (PG.State, SMTP.Config, PM.Config, RE.State, API.Config, GCS.Config)

newtype App a = App
  { unApp :: ReaderT State (KatipContextT IO) a
  }
  deriving
    ( Applicative,
      Functor,
      Monad,
      MonadReader State,
      MonadIO,
      KatipContext,
      Katip,
      MonadCatch,
      MonadThrow
    )

instance AuthService App where
  register = D.register
  verifyEmail = D.verifyEmail
  login = D.login
  deleteAccount = D.deleteAccount
  logout = D.logout
  forgotPassword = D.forgotPassword
  resetPassword = D.resetPassword
  authenticate = D.authenticate

  getUser = D.getUser
  getUserDetails = D.getUserDetails
  setUserDetails = D.setUserDetails
  searchDirectory = D.searchDirectory
  searchDirectory2 = D.searchDirectory2
  fetchPerson = D.fetchPerson
  getUsersCount = D.getUsersCount
  setAvatar = D.setAvatar

  createRequest = D.createRequest
  fetchAllRequestsSent = D.fetchAllRequestsSent
  fetchAllRequestsReceived = D.fetchAllRequestsReceived
  setRequestAccepted = D.setRequestAccepted
  setRequestIgnored = D.setRequestIgnored
  cancelRequest = D.cancelRequest

  fetchContacts = D.fetchContacts
  fetchContactDetails = D.fetchContactDetails

  getCounters = D.getCounters

  createInvite = D.createInvite

instance AuthRepo App where
  insertUser = PG.insertUser
  setEmailVerified = PG.setEmailVerified
  getCurrentUser = PG.getCurrentUser
  deleteAuth = PG.deleteAuth
  updatePassword = PG.updatePassword

instance SaltProvider App where
  generateSalt = C.generateSalt

instance PasswordHasher App where
  hashPassword = C.hashPassword

instance EmailNotifier App where
  notifyEmailVerification = PM.sendEmailVerification
  notifyPasswordReset = PM.sendResetPasswordEmail
  notifyRequest = PM.sendRequestNotificationEmail
  notifyRequestAccept = PM.sendAcceptRequestNotificationEmail
  notifyInvite = PM.sendInvite
  notifyNewAccountCreated = SMTP.sendNewAccountCreated

instance SessionRepo App where
  newSession = RE.newSession
  isSessionValid = RE.isSessionValid
  deleteSession = RE.deleteSession

instance ResetPasswordRepo App where
  newResetToken = RE.newResetToken
  checkResetToken = RE.checkResetToken
  deleteResetToken = RE.deleteResetToken

instance UserRepo App where
  selectUserDetails = PG.selectUserDetails
  updateUserDetails = PG.updateUserDetails
  selectDirectoryUsers = PG.selectDirectoryUsers
  selectDirectoryUsers2 = PG.selectDirectoryUsers2
  selectUser = PG.selectUser
  selectUsersCount = PG.selectUsersCount
  selectUserByEmail = PG.selectUserByEmail

instance RequestRepo App where
  insertRequest = PG.insertRequest
  getPendingSentRequests = PG.getPendingSentRequests
  getPendingReceivedRequests = PG.getPendingReceivedRequests
  updateRequestAccepted = PG.updateRequestAccepted
  updateRequestIgnored = PG.updateRequestIgnored
  selectSentRequest = PG.selectSentRequest
  selectReceivedRequest = PG.selectReceivedRequest
  getSentRequestsCount = PG.getSentRequestsCount
  getReceivedRequestsCount = PG.getReceivedRequestsCount
  deleteRequest = PG.deleteRequest

instance ContactRepo App where
  getContacts = PG.getContacts
  getContactDetails = PG.getContactDetails
  getContactsCount = PG.getContactsCount

instance EmailRepo App where
  insertEmail = PG.insertEmail

instance InviteRepo App where
  insertInvite = PG.insertInvite
  selectInvitesSendersIds = PG.selectInvitesSendersIds
  deleteInvites = PG.deleteInvites

instance AvatarRepo App where
  storeAvatar = GCS.storeAvatar

main :: IO ()
main = do
  (Config scotty postgres smtp postmark environment gcs) <- Config.read "conf.yaml"
  withKatip environment $ \logEnvironment ->
    PG.withState postgres $ \pgState -> do
      RE.withState $ \redisState -> do
        let state = (pgState, smtp, postmark, redisState, scotty, gcs)
        let runner = runKatipContextT logEnvironment () mempty . flip runReaderT state . unApp
        API.main scotty runner
        SAPI.main