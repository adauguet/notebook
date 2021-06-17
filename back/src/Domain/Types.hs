{-# LANGUAGE MultiParamTypeClasses #-}

module Domain.Types
  ( module Domain.Types,
    module Domain.AccountData,
    module Domain.Address,
    module Domain.Auth,
    module Domain.Card.Data,
    module Domain.Contact,
    module Domain.Counters,
    module Domain.CurrentUser,
    module Domain.CurrentUserDetails,
    module Domain.CurrentUserId,
    module Domain.DirectoryUser,
    module Domain.Name,
    module Domain.Person,
    module Domain.PhoneNumber,
    module Domain.Request,
    module Domain.ResetPasswordData,
    module Domain.SessionId,
    module Domain.User,
    module Domain.UserId,
    module Domain.VerificationCode,
    module Domain.Form,
    module Domain.Card
  )
where

import ClassyPrelude
    ( Eq, Monad, Show, Bool, Int, Maybe, Either, Text )
import Domain.AccountData
import Domain.Address
import Domain.Auth
import Domain.Card.Data
import Domain.Contact
import Domain.Counters
import Domain.CurrentUser
import Domain.CurrentUserDetails
import Domain.CurrentUserId
import Domain.DirectoryUser
import Domain.Name
import Domain.Person
import Domain.PhoneNumber
import Domain.Request
import Domain.ResetPasswordData
import Domain.SessionId
import Domain.User
import Domain.UserId
import Domain.VerificationCode
import Domain.Form
import Data.UUID
import Domain.Card

-- typeclasses

class (Monad m) => AuthService m where
  register :: AccountData -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (CurrentUserDetails, SessionId))
  deleteAccount :: CurrentUserId -> SessionId -> Auth -> m (Either AccountDeletionError ())
  logout :: CurrentUserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: ResetPasswordData -> m (Either ResetPasswordError ())
  authenticate :: SessionId -> m (Either Text CurrentUserId)

  -- current user
  getCurrentUserDetails :: CurrentUserId -> m (Either Text CurrentUserDetails)
  setCurrentUserDetails :: CurrentUserId -> CurrentUserDetailsData -> m (Either Text ())
  getCurrentUserCounters :: CurrentUserId -> m (Either Text Counters)
  setCurrentUserName :: CurrentUserId -> Name -> m (Either Text ())
  setCurrentUserEmails :: CurrentUserId -> [Email] -> m (Either Text ())
  setCurrentUserPhoneNumbers :: CurrentUserId -> [PhoneNumber] -> m (Either Text ())
  setCurrentUserAddresses :: CurrentUserId -> [Address] -> m (Either Text ())
  completeOnboarding :: CurrentUserId -> m (Either Text ())

  -- user
  getUser :: UserId -> m (Either Text User)
  searchDirectory :: CurrentUserId -> Text -> m (Either Text [DirectoryUser])
  searchDirectory2 :: CurrentUserId -> Text -> m (Either Text [DirectoryUser2])
  fetchPerson :: CurrentUserId -> UserId -> m (Either Text Person)

  -- requests
  createRequest :: CurrentUserId -> UserId -> m (Either CreateRequestError ())
  fetchAllRequestsSent :: CurrentUserId -> m [RequestedUser]
  fetchAllRequestsReceived :: CurrentUserId -> m [RequestingUser]
  setRequestAccepted :: CurrentUserId -> UserId -> m (Either Text ())
  setRequestIgnored :: CurrentUserId -> UserId -> m (Either Text ())
  cancelRequest :: CurrentUserId -> UserId -> m (Either Text ())

  -- contact
  fetchDetailedContacts :: CurrentUserId -> m [ContactUser]
  fetchContactDetails :: CurrentUserId -> UserId -> m (Either Text ContactUser)
  fetchContacts :: CurrentUserId -> m (Either Text [Contact])

  -- invites
  createInvite :: CurrentUserId -> Email -> m (Either CreateInviteError ())

  -- cards
  createCards :: CurrentUserId -> [CardData] -> m (Either Text ())
  createCard :: CurrentUserId -> CardData -> m (Either Text CardId)
  setCard :: CurrentUserId -> CardId -> CardData -> m (Either Text Card)
  removeCard :: CurrentUserId -> CardId -> m (Either Text ())
  getCard :: CurrentUserId -> CardId -> m (Either Text Card)

  -- forms
  createForm :: CurrentUserId -> FormData -> m (Either Text Form)
  putForm :: CurrentUserId -> FormId -> FormData -> m (Either Text ())
  removeForm :: CurrentUserId -> FormId -> m (Either Text ())
  getForms :: CurrentUserId -> m (Either Text [Form])
  getFormByUUID :: UUID -> m (Either Text Form)
  getForm :: FormId -> m (Either Text Form)

  -- form answers
  getFormAnswers :: CurrentUserId -> FormId -> m (Either Text [FormAnswer])
  postFormAnswer :: UUID -> FormAnswerData -> m (Either Text ())

class (Monad m) => AuthRepo m where
  insertUser :: Email -> HashedPassword -> Salt -> Text -> Text -> m (Either RegistrationError (UserId, VerificationCode))
  updateEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  selectCurrentUserFromEmail :: Email -> m (Maybe CurrentUser)
  deleteAuth :: Email -> HashedPassword -> m (Either AccountDeletionError ())
  updatePassword :: Email -> HashedPassword -> m (Either ResetPasswordError ())

class (Monad m) => SaltProvider m where
  generateSalt :: Int -> m Salt

class (Monad m) => PasswordHasher m where
  hashPassword :: Password -> Salt -> m HashedPassword

class (Monad m) => EmailNotifier m where
  notifyEmailVerification :: User -> VerificationCode -> m ()
  notifyPasswordReset :: User -> ResetToken -> m ()
  notifyRequest :: CurrentUser -> User -> m ()
  notifyRequestAccept :: User -> CurrentUser -> m ()
  notifyInvite :: CurrentUser -> Email -> m ()
  notifyNewAccountCreated :: Text -> Text -> m ()

class (Monad m) => SessionRepo m where
  newSession :: CurrentUserId -> m (Maybe SessionId)
  isSessionValid :: SessionId -> m (Maybe CurrentUserId)
  deleteSession :: SessionId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUser :: UserId -> m (Either Text User)
  selectCurrentUser :: CurrentUserId -> m (Either Text CurrentUser)
  selectDirectoryUsers :: CurrentUserId -> Text -> m (Either Text [DirectoryUser])
  selectDirectoryUsers2 :: CurrentUserId -> Text -> m (Either Text [DirectoryUser2])
  selectUserByEmail :: Email -> m (Either SelectUserByEmailError User)
  updateHasCompletedOnboarding :: CurrentUserId -> m (Either Text ())

  selectCurrentUserDetails :: CurrentUserId -> m (Either Text CurrentUserDetails)
  updateCurrentUserName :: CurrentUserId -> Name -> m (Either Text ())

class (Monad m) => EmailRepo m where
  insertEmail :: UserId -> Email -> m (Either Text ())
  deleteEmails :: CurrentUserId -> m (Either Text ())
  insertEmails :: CurrentUserId -> [Email] -> m (Either Text ())

class (Monad m) => PhoneNumberRepo m where
  deletePhoneNumbers :: CurrentUserId -> m (Either Text ())
  insertPhoneNumbers :: CurrentUserId -> [PhoneNumber] -> m (Either Text ())

class (Monad m) => AddressRepo m where
  deleteAddresses :: CurrentUserId -> m (Either Text ())
  insertAddresses :: CurrentUserId -> [Address] -> m (Either Text ())

class (Monad m) => RequestRepo m where
  insertRequest :: CurrentUserId -> UserId -> m (Either CreateRequestError ())
  selectPendingSentRequests :: CurrentUserId -> m [RequestedUser]
  selectPendingReceivedRequests :: CurrentUserId -> m [RequestingUser]
  updateRequestAccepted :: CurrentUserId -> UserId -> m (Either Text ())
  updateRequestIgnored :: CurrentUserId -> UserId -> m (Either Text ())
  selectSentRequest :: CurrentUserId -> UserId -> m (Maybe RequestedUser)
  selectReceivedRequest :: CurrentUserId -> UserId -> m (Maybe RequestingUser)
  selectSentRequestsCount :: CurrentUserId -> m (Either Text Int)
  selectReceivedRequestsCount :: CurrentUserId -> m (Either Text Int)
  deleteRequest :: CurrentUserId -> UserId -> m (Either Text ())

class (Monad m) => ContactRepo m where
  selectDetailedContacts :: CurrentUserId -> m [ContactUser]
  selectContactDetails :: CurrentUserId -> UserId -> m (Either Text ContactUser)
  selectContactsCount :: CurrentUserId -> m (Either Text Int)
  selectContacts :: CurrentUserId -> m (Either Text [Contact])

class (Monad m) => InviteRepo m where
  insertInvite :: CurrentUserId -> Email -> m (Either CreateInviteError ())
  selectInvitesSendersIds :: Email -> m (Either Text [CurrentUserId])
  deleteInvites :: Email -> m (Either Text ())

class (Monad m) => CardRepo m where
  insertCards :: CurrentUserId -> [CardData] -> m (Either Text ())
  updateCard :: CurrentUserId -> CardId -> CardData -> m (Either Text ())
  deleteCard :: CurrentUserId -> CardId -> m (Either Text ())
  selectContactCard :: CurrentUserId -> CardId -> m (Either Text Card)
  insertCard :: UserId -> CardData -> m (Either Text CardId)

class (Monad m) => FormRepo m where
  insertForm :: CurrentUserId -> FormData -> m (Either Text FormId)
  updateForm :: CurrentUserId -> FormId -> FormData -> m (Either Text ())
  deleteForm :: CurrentUserId -> FormId -> m (Either Text ())
  selectForm :: FormId -> m (Either Text Form)
  selectFormByUUID :: UUID -> m (Either Text Form)
  selectForms :: CurrentUserId -> m (Either Text [Form])

class (Monad m) => FormAnswerRepo m where
  insertFormAnswer :: FormId -> FormAnswerData -> m (Either Text ())
  selectFormAnswers :: FormId -> m (Either Text [FormAnswerRow])

-- Errors

data EmailVerificationError
  = EmailVerificationErrorInvalidCode
  | EmailVerificationErrorInvalidEmail
  | EmailVerificationErrorEmailAlreadyVerified
  | EmailVerificationErrorUnknown Text
  deriving (Show, Eq)

data RegistrationError
  = RegistrationErrorEmailTaken
  | RegistrationErrorUnknown Text
  | RegistrationErrorSqlError Text
  | RegistrationErrorCouldNotSelectInvites Text
  | RegistrationErrorCouldNotDeleteInvites Text
  | RegistrationErrorCouldNotSelectUser Text
  deriving (Show, Eq)

data LoginError
  = LoginErrorInvalidEmail
  | LoginErrorInvalidPassword
  | LoginErrorCouldNotCreateSession
  | LoginErrorEmailNotVerified
  deriving (Show, Eq)

data ConnectionError
  = ConnectionErrorInvalidSessionId
  deriving (Show, Eq)

data AccountDeletionError
  = AccountDeletionErrorInvalidAccount
  | AccountDeletionErrorUnknown Text
  | AccountDeletionErrorDeleteSessionError
  | AccountDeletionErrorInvalidAuth
  deriving (Show, Eq)

data LogoutError
  = LogoutErrorUnknown
  | LogoutErrorCouldNotDeleteSession
  deriving (Show, Eq)

data ForgotPasswordError
  = ForgotPasswordErrorCouldNotCreateResetToken
  | ForgotPasswordErrorCouldNotSelectUser
  deriving (Show, Eq)

data ResetPasswordError
  = ResetPasswordErrorInvalidToken
  | ResetPasswordErrorUnknwon
  | ResetPasswordErrorInvalidAuth
  | ResetPasswordErrorCouldNotDeleteResetToken
  deriving (Show, Eq)

data CreateRequestError
  = CreateRequestError
  | CreateRequestErrorCouldNotFetchSender Text
  | CreateRequestErrorCouldNotFetchRecipient Text
  deriving (Show, Eq)

data CreateInviteError
  = CreateInviteErrorUserAlreadyExists
  | CreateInviteErrorCountNotSelectCurrentUser Text
  | CreateInviteErrorCouldNotSelectUserByEmail Text
  | CreateInviteErrorCouldNotCreateInvite Text

data SelectUserByEmailError
  = SelectUserByEmailErrorNotFound
  | SelectUserByEmailMultipleResults Int
  | SelectUserByEmailErrorUnexpected Text