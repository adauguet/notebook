{-# LANGUAGE MultiParamTypeClasses #-}

module Domain.Types
  ( module Domain.Types,
    module Domain.User,
    module Domain.Invite,
    module Domain.Auth,
    module Domain.Contact,
    module Domain.PhoneNumber,
    module Domain.Address,
    module Domain.SessionId,
    module Domain.Person,
    module Domain.AccountData,
    module Domain.ResetPasswordData,
    module Domain.DirectoryUser,
  )
where

import ClassyPrelude
import Domain.AccountData
import Domain.Address
import Domain.Auth
import Domain.Contact
import Domain.DirectoryUser
import Domain.Invite
import Domain.Person
import Domain.PhoneNumber
import Domain.ResetPasswordData
import Domain.SessionId
import Domain.User

-- typeclasses

class (Monad m) => AuthService m where
  register :: AccountData -> m (Either RegistrationError ())
  verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  login :: Auth -> m (Either LoginError (CurrentUser, SessionId))
  deleteAccount :: UserId -> SessionId -> Auth -> m (Either AccountDeletionError ())
  logout :: UserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: ResetPasswordData -> m (Either ResetPasswordError ())
  authenticate :: SessionId -> m (Either Text UserId)

  -- user, current
  getUser :: UserId -> m (Either Text User)
  getUserDetails :: UserId -> m (Either Text UserDetails)
  setUserDetails :: UserId -> UserDetails -> m (Either Text ())
  searchUsers :: UserId -> Text -> m [User]
  searchDirectory :: UserId -> Text -> m (Either Text [DirectoryUser])
  fetchPerson :: UserId -> UserId -> m (Either Text Person)

  -- invite
  createInvite :: UserId -> UserId -> m (Either CreateInviteError ())
  fetchAllInvitesSent :: UserId -> m [InvitedUser]
  fetchAllInvitesReceived :: UserId -> m [InvitingUser]
  setInviteAccepted :: UserId -> UserId -> m (Either Text ())
  setInviteIgnored :: UserId -> UserId -> m (Either Text ())
  cancelInvite :: UserId -> UserId -> m (Either Text ())

  -- contact
  fetchContacts :: UserId -> m [Contact]
  fetchContactDetails :: UserId -> UserId -> m (Either Text UserDetails)

  getCounters :: UserId -> m (Either Text Counters)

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
  notifyInvite :: User -> Email -> m ()
  notifyInviteAccept :: User -> Email -> m ()

class (Monad m) => SessionRepo m where
  newSession :: UserId -> m (Maybe SessionId)
  isSessionValid :: SessionId -> m (Maybe UserId)
  deleteSession :: SessionId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUserDetails :: UserId -> m (Either Text UserDetails)
  updateUserDetails :: UserId -> UserDetails -> m (Either Text ())
  selectUsers :: UserId -> Text -> m [User]
  selectDirectoryUsers :: UserId -> Text -> m (Either Text [DirectoryUser])
  selectUser :: UserId -> m (Either Text User)

class (Monad m) => EmailRepo m where
  insertEmail :: UserId -> Email -> m (Either Text ())

class (Monad m) => InviteRepo m where
  insertInvite :: UserId -> UserId -> m (Either CreateInviteError ())
  getPendingSentInvites :: UserId -> m [InvitedUser]
  getPendingReceivedInvites :: UserId -> m [InvitingUser]
  updateInviteAccepted :: UserId -> UserId -> m (Either Text ())
  updateInviteIgnored :: UserId -> UserId -> m (Either Text ())
  selectSentInvite :: UserId -> UserId -> m (Maybe InvitedUser)
  selectReceivedInvite :: UserId -> UserId -> m (Maybe InvitingUser)
  getSentInvitesCount :: UserId -> m (Either Text Int)
  getReceivedInvitesCount :: UserId -> m (Either Text Int)
  deleteInvite :: UserId -> UserId -> m (Either Text ())

class (Monad m) => ContactRepo m where
  getContacts :: UserId -> m [Contact]
  getContactDetails :: UserId -> UserId -> m (Either Text UserDetails)
  getContactsCount :: UserId -> m (Either Text Int)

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
  deriving (Show, Eq)

data ResetPasswordError
  = ResetPasswordErrorInvalidToken
  | ResetPasswordErrorUnknwon
  | ResetPasswordErrorInvalidAuth
  | ResetPasswordErrorCouldNotDeleteResetToken
  deriving (Show, Eq)

data CreateInviteError
  = CreateInviteError
  | CreateInviteErrorCouldNotFetchSender Text
  | CreateInviteErrorCouldNotFetchRecipient Text
  deriving (Show, Eq)