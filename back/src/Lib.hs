module Lib (main) where

import ClassyPrelude hiding (Builder)
import Config
import Control.Exception.Safe
import qualified Crypto as C
import qualified Domain.Service as D
import Domain.Types
import Katip
    ( runKatipContextT, Katip, KatipContext, KatipContextT )
import Log
import qualified PostgreSQL.Main as PG
import qualified Postmark as PM
import qualified Redis.Common as RE
import qualified Redis.ResetTokenRepo as RE
import qualified Redis.SessionRepo as RE
import qualified SMTP
import qualified Scotty.API as API
import qualified Scotty.Config as API

type State = (PG.State, SMTP.Config, PM.Config, RE.State, API.Config)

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

  getCurrentUserDetails = D.getCurrentUserDetails
  setCurrentUserDetails = D.setCurrentUserDetails
  getCurrentUserCounters = D.getCurrentUserCounters
  setCurrentUserName = D.setCurrentUserName
  setCurrentUserEmails = D.setCurrentUserEmails
  setCurrentUserPhoneNumbers = D.setCurrentUserPhoneNumbers
  setCurrentUserAddresses = D.setCurrentUserAddresses
  completeOnboarding = D.completeOnboarding

  getUser = D.getUser
  searchDirectory = D.searchDirectory
  searchDirectory2 = D.searchDirectory2
  fetchPerson = D.fetchPerson

  createRequest = D.createRequest
  fetchAllRequestsSent = D.fetchAllRequestsSent
  fetchAllRequestsReceived = D.fetchAllRequestsReceived
  setRequestAccepted = D.setRequestAccepted
  setRequestIgnored = D.setRequestIgnored
  cancelRequest = D.cancelRequest

  fetchDetailedContacts = D.fetchDetailedContacts
  fetchContactDetails = D.fetchContactDetails
  fetchContacts = D.fetchContacts

  createInvite = D.createInvite

  createCards = D.createCards
  setCard = D.setCard
  removeCard = D.removeCard
  createCard = D.createCard
  getCard = D.getCard

  createForm = D.createForm
  putForm = D.putForm
  removeForm = D.removeForm
  getForms = D.getForms
  getForm = D.getForm
  getFormByUUID = D.getFormByUUID

  postFormAnswer = D.postFormAnswer
  getFormAnswers = D.getFormAnswers

instance AuthRepo App where
  insertUser = PG.insertUser
  updateEmailVerified = PG.updateEmailVerified
  selectCurrentUserFromEmail = PG.selectCurrentUserFromEmail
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
  selectCurrentUserDetails = PG.selectCurrentUserDetails
  selectDirectoryUsers = PG.selectDirectoryUsers
  selectDirectoryUsers2 = PG.selectDirectoryUsers2
  selectUser = PG.selectUser
  selectCurrentUser = PG.selectCurrentUser
  selectUserByEmail = PG.selectUserByEmail
  updateCurrentUserName = PG.updateCurrentUserName
  updateHasCompletedOnboarding = PG.updateHasCompletedOnboarding

instance RequestRepo App where
  insertRequest = PG.insertRequest
  selectPendingSentRequests = PG.selectPendingSentRequests
  selectPendingReceivedRequests = PG.selectPendingReceivedRequests
  updateRequestAccepted = PG.updateRequestAccepted
  updateRequestIgnored = PG.updateRequestIgnored
  selectSentRequest = PG.selectSentRequest
  selectReceivedRequest = PG.selectReceivedRequest
  selectSentRequestsCount = PG.selectSentRequestsCount
  selectReceivedRequestsCount = PG.selectReceivedRequestsCount
  deleteRequest = PG.deleteRequest

instance ContactRepo App where
  selectDetailedContacts = PG.selectDetailedContacts
  selectContactDetails = PG.selectContactDetails
  selectContactsCount = PG.selectContactsCount
  selectContacts = PG.selectContacts

instance EmailRepo App where
  insertEmail = PG.insertEmail
  deleteEmails = PG.deleteEmails
  insertEmails = PG.insertEmails

instance PhoneNumberRepo App where
  deletePhoneNumbers = PG.deletePhoneNumbers
  insertPhoneNumbers = PG.insertPhoneNumbers

instance AddressRepo App where
  deleteAddresses = PG.deleteAddresses
  insertAddresses = PG.insertAddresses

instance InviteRepo App where
  insertInvite = PG.insertInvite
  selectInvitesSendersIds = PG.selectInvitesSendersIds
  deleteInvites = PG.deleteInvites

instance CardRepo App where
  insertCards = PG.insertCards
  updateCard = PG.updateCard
  deleteCard = PG.deleteCard
  selectContactCard = PG.selectContactCard
  insertCard = PG.insertCard

instance FormRepo App where
  insertForm = PG.insertForm
  updateForm = PG.updateForm
  deleteForm = PG.deleteForm
  selectForm = PG.selectForm
  selectFormByUUID = PG.selectFormByUUID
  selectForms = PG.selectForms

instance FormAnswerRepo App where
  insertFormAnswer = PG.insertFormAnswer
  selectFormAnswers = PG.selectFormAnswers


main :: IO ()
main = do
  (Config scotty postgres smtp postmark environment) <- Config.read "conf.yaml"
  withKatip environment $ \logEnvironment ->
    PG.withState postgres $ \pgState -> do
      RE.withState $ \redisState -> do
        let state = (pgState, smtp, postmark, redisState, scotty)
        let runner = runKatipContextT logEnvironment () mempty . flip runReaderT state . unApp
        API.main scotty runner