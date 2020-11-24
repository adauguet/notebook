module Domain.Types
  ( module Domain.Types,
    module Domain.User,
    module Domain.Request,
    module Domain.CurrentUser,
    module Domain.Auth,
    module Domain.Contact,
    module Domain.PhoneNumber,
    module Domain.Address,
    module Domain.SessionId,
    module Domain.Person,
  )
where

import ClassyPrelude
import Domain.Address
import Domain.Auth
import Domain.Contact
import Domain.CurrentUser
import Domain.Person
import Domain.PhoneNumber
import Domain.Request
import Domain.SessionId
import Domain.User

type VerificationCode = Text

type ResetToken = Text

-- typeclasses

class (Monad m) => AuthService m where
  register :: Auth -> CurrentUser -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (CurrentUserId, CurrentUser, SessionId))
  connect :: CurrentUserId -> SessionId -> m (Either ConnectionError CurrentUser)
  deleteAccount :: CurrentUserId -> Auth -> m (Either AccountDeletionError ())
  logout :: CurrentUserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: Email -> Password -> ResetToken -> m (Either ResetPasswordError ())

  -- user, current
  getUserDetails :: CurrentUserId -> m (Either () UserDetails)
  setUserDetails :: CurrentUserId -> UserDetails -> m (Either Text ())
  searchUsers :: CurrentUserId -> Text -> m [User]
  fetchPerson :: CurrentUserId -> UserId -> m (Either Text Person)

  -- request
  createRequest :: CurrentUserId -> UserId -> m (Either RequestError ())
  fetchAllRequestsSent :: CurrentUserId -> m [SentRequest]
  fetchAllRequestsReceived :: CurrentUserId -> m [ReceivedRequest]
  setRequestAccepted :: CurrentUserId -> RequestId -> m (Either Text ())
  setRequestDenied :: CurrentUserId -> RequestId -> m (Either Text ())

  -- contact
  fetchContacts :: CurrentUserId -> m [Contact]
  fetchContactDetails :: CurrentUserId -> UserId -> m (Either Text UserDetails)

class (Monad m) => AuthRepo m where
  insertUser :: Auth -> CurrentUser -> m (Either RegistrationError VerificationCode)
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  getUserByAuth :: Auth -> m (Maybe (CurrentUserId, CurrentUser, Bool))
  deleteAuth :: Auth -> m (Either AccountDeletionError ())
  updatePassword :: Email -> Password -> m (Either ResetPasswordError ())

class (Monad m) => EmailNotifier m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()
  notifyPasswordReset :: Email -> ResetToken -> m ()

class (Monad m) => SessionRepo m where
  newSession :: CurrentUserId -> CurrentUser -> m (Maybe SessionId)
  isSessionValid :: CurrentUserId -> SessionId -> m (Maybe CurrentUser)
  deleteSession :: CurrentUserId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUserDetails :: CurrentUserId -> m (Either () UserDetails)
  updateUserDetails :: CurrentUserId -> UserDetails -> m (Either Text ())
  selectUsers :: CurrentUserId -> Text -> m [User]
  selectUser :: CurrentUserId -> UserId -> m (Either Text User)

class (Monad m) => RequestRepo m where
  insertRequest :: CurrentUserId -> UserId -> m (Either RequestError ())
  getPendingSentRequests :: CurrentUserId -> m [SentRequest]
  getPendingReceivedRequests :: CurrentUserId -> m [ReceivedRequest]
  updateRequestAccepted :: CurrentUserId -> RequestId -> m (Either Text ())
  updateRequestDenied :: CurrentUserId -> RequestId -> m (Either Text ())
  selectSentRequest :: CurrentUserId -> UserId -> m (Maybe SentRequest)
  selectReceivedRequest :: CurrentUserId -> UserId -> m (Maybe ReceivedRequest)

class (Monad m) => ContactRepo m where
  getContacts :: CurrentUserId -> m [Contact]
  getContactDetails :: CurrentUserId -> UserId -> m (Either Text UserDetails)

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
  deriving (Show, Eq)

data LoginError
  = LoginErrorInvalidAuth
  | LoginErrorEmailNotVerified
  deriving (Show, Eq)

data ConnectionError
  = ConnectionErrorInvalidSessionId
  deriving (Show, Eq)

data AccountDeletionError
  = AccountDeletionErrorInvalidAccount
  | AccountDeletionErrorUnknown
  | AccountDeletionErrorDeleteSessionError
  deriving (Show, Eq)

data LogoutError
  = LogoutErrorInvalidSession
  | LogoutErrorUnknown
  deriving (Show, Eq)

data ForgotPasswordError
  = ForgotPasswordErrorCouldNotCreateResetToken
  deriving (Show, Eq)

data ResetPasswordError
  = ResetPasswordErrorInvalidToken
  | ResetPasswordErrorUnknwon
  deriving (Show, Eq)

data RequestError
  = RequestError
  deriving (Show, Eq)