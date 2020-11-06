module Domain.Types
  ( module Domain.Types,
    module Domain.Person,
    module Domain.Request,
    module Domain.User,
    module Domain.Auth,
    module Domain.Contact,
  )
where

import ClassyPrelude
import Data.Aeson
import Domain.Auth
import Domain.Contact
import Domain.Person
import Domain.Request
import Domain.User

newtype SessionId = SessionId Text deriving (Show, Eq, ToJSON)

type VerificationCode = Text

type ResetToken = Text

-- typeclasses

class (Monad m) => AuthService m where
  register :: Auth -> User -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (UserId, User, SessionId))
  connect :: UserId -> SessionId -> m (Either ConnectionError User)
  deleteAccount :: UserId -> Auth -> m (Either AccountDeletionError ())
  logout :: UserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: Email -> Password -> ResetToken -> m (Either ResetPasswordError ())
  getPersons :: UserId -> m (Either () [Person])
  getUser :: UserId -> m (Either () User)
  createRequest :: UserId -> UserId -> m (Either RequestError ())
  fetchAllRequestsSent :: UserId -> m [Request]
  fetchAllRequestsReceived :: UserId -> m [Request]
  setRequestAccepted :: UserId -> RequestId -> m (Either Text ())
  setRequestDenied :: UserId -> RequestId -> m (Either Text ())
  fetchContacts :: UserId -> m [Contact]

class (Monad m) => AuthRepo m where
  insertUser :: Auth -> User -> m (Either RegistrationError VerificationCode)
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  findUserByAuth :: Auth -> m (Maybe (UserId, User, Bool))
  deleteAuth :: Auth -> m (Either AccountDeletionError ())
  updatePassword :: Email -> Password -> m (Either ResetPasswordError ())

class (Monad m) => EmailNotifier m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()
  notifyPasswordReset :: Email -> ResetToken -> m ()

class (Monad m) => SessionRepo m where
  newSession :: UserId -> User -> m (Maybe SessionId)
  isSessionValid :: UserId -> SessionId -> m (Maybe User)
  deleteSession :: UserId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectPersons :: UserId -> m (Either () [Person])
  selectUser :: UserId -> m (Either () User)

class (Monad m) => RequestRepo m where
  insertRequest :: UserId -> UserId -> m (Either RequestError ())
  getPendingSentRequests :: UserId -> m [Request]
  getPendingReceivedRequests :: UserId -> m [Request]
  updateRequestAccepted :: UserId -> RequestId -> m (Either Text ())
  updateRequestDenied :: UserId -> RequestId -> m (Either Text ())

class (Monad m) => ContactRepo m where
  getContacts :: UserId -> m [Contact]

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