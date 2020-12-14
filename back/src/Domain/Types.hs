{-# LANGUAGE MultiParamTypeClasses #-}

module Domain.Types
  ( module Domain.Types,
    module Domain.User,
    module Domain.Request,
    module Domain.Auth,
    module Domain.Contact,
    module Domain.PhoneNumber,
    module Domain.Address,
    module Domain.SessionId,
    module Domain.Person,
    module Domain.AccountData,
    module Domain.ResetPasswordData,
  )
where

import ClassyPrelude
import Domain.AccountData
import Domain.Address
import Domain.Auth
import Domain.Contact
import Domain.Person
import Domain.PhoneNumber
import Domain.Request
import Domain.ResetPasswordData
import Domain.SessionId
import Domain.User

-- typeclasses

class (Monad m) => AuthService m where
  register :: AccountData -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (CurrentUser, SessionId))
  connect :: UserId -> SessionId -> m (Either ConnectionError User)
  deleteAccount :: UserId -> Auth -> m (Either AccountDeletionError ())
  logout :: UserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: ResetPasswordData -> m (Either ResetPasswordError ())

  -- user, current
  getUserDetails :: UserId -> m (Either () UserDetails)
  setUserDetails :: UserId -> UserDetails -> m (Either Text ())
  searchUsers :: UserId -> Text -> m [User]
  fetchPerson :: UserId -> UserId -> m (Either Text Person)

  -- request
  createRequest :: UserId -> UserId -> m (Either RequestError ())
  fetchAllRequestsSent :: UserId -> m [SentRequest]
  fetchAllRequestsReceived :: UserId -> m [ReceivedRequest]
  setRequestAccepted :: UserId -> RequestId -> m (Either Text ())
  setRequestDenied :: UserId -> RequestId -> m (Either Text ())

  -- contact
  fetchContacts :: UserId -> m [Contact]
  fetchContactDetails :: UserId -> UserId -> m (Either Text UserDetails)

class (Monad m) => AuthRepo m where
  insertUser :: Email -> HashedPassword -> Salt -> Text -> Text -> m (Either RegistrationError (UserId, VerificationCode))
  setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  getCurrentUser :: Email -> m (Maybe CurrentUser)
  deleteAuth :: Email -> HashedPassword -> m (Either AccountDeletionError ())
  updatePassword :: Email -> HashedPassword -> m (Either ResetPasswordError ())

class (Monad m) => SaltProvider m where
  generateSalt :: Int -> m Salt

class (Monad m) => PasswordHasher m where
  hashPassword :: Password -> Salt -> m HashedPassword

class (Monad m) => EmailNotifier m where
  notifyEmailVerification :: Email -> VerificationCode -> m ()
  notifyPasswordReset :: Email -> ResetToken -> m ()

class (Monad m) => SessionRepo m where
  newSession :: CurrentUser -> m (Maybe SessionId)
  isSessionValid :: UserId -> SessionId -> m (Maybe User)
  deleteSession :: UserId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUserDetails :: UserId -> m (Either () UserDetails)
  updateUserDetails :: UserId -> UserDetails -> m (Either Text ())
  selectUsers :: UserId -> Text -> m [User]
  selectUser :: UserId -> UserId -> m (Either Text User)

class (Monad m) => EmailRepo m where
  insertEmail :: UserId -> Email -> m (Either Text ())

class (Monad m) => RequestRepo m where
  insertRequest :: UserId -> UserId -> m (Either RequestError ())
  getPendingSentRequests :: UserId -> m [SentRequest]
  getPendingReceivedRequests :: UserId -> m [ReceivedRequest]
  updateRequestAccepted :: UserId -> RequestId -> m (Either Text ())
  updateRequestDenied :: UserId -> RequestId -> m (Either Text ())
  selectSentRequest :: UserId -> UserId -> m (Maybe SentRequest)
  selectReceivedRequest :: UserId -> UserId -> m (Maybe ReceivedRequest)

class (Monad m) => ContactRepo m where
  getContacts :: UserId -> m [Contact]
  getContactDetails :: UserId -> UserId -> m (Either Text UserDetails)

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
  | AccountDeletionErrorUnknown Text
  | AccountDeletionErrorDeleteSessionError
  | AccountDeletionErrorInvalidAuth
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
  | ResetPasswordErrorInvalidAuth
  | ResetPasswordErrorCouldNotDeleteResetToken
  deriving (Show, Eq)

data RequestError
  = RequestError
  deriving (Show, Eq)