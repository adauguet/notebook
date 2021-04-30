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
    module Domain.DirectoryUser,
  )
where

import ClassyPrelude
import Domain.AccountData
import Domain.Address
import Domain.Auth
import Domain.Contact
import Domain.DirectoryUser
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
  deleteAccount :: UserId -> SessionId -> Auth -> m (Either AccountDeletionError ())
  logout :: UserId -> SessionId -> m (Either LogoutError ())
  forgotPassword :: Email -> m (Either ForgotPasswordError ())
  resetPassword :: ResetPasswordData -> m (Either ResetPasswordError ())
  authenticate :: SessionId -> m (Either Text UserId)

  -- user, current
  getUser :: UserId -> m (Either Text User)
  getUserDetails :: UserId -> m (Either Text UserDetails)
  setUserDetails :: UserId -> UserDetails -> m (Either Text ())
  searchDirectory :: UserId -> Text -> m (Either Text [DirectoryUser])
  searchDirectory2 :: UserId -> Text -> m (Either Text [DirectoryUser2])
  fetchPerson :: UserId -> UserId -> m (Either Text Person)
  getUsersCount :: m (Either Text Int)
  setAvatar :: UserId -> LByteString -> m (Either Text ())

  -- requests
  createRequest :: UserId -> UserId -> m (Either CreateRequestError ())
  fetchAllRequestsSent :: UserId -> m [RequestedUser]
  fetchAllRequestsReceived :: UserId -> m [RequestingUser]
  setRequestAccepted :: UserId -> UserId -> m (Either Text ())
  setRequestIgnored :: UserId -> UserId -> m (Either Text ())
  cancelRequest :: UserId -> UserId -> m (Either Text ())

  -- contact
  fetchContacts :: UserId -> m [Contact]
  fetchContactDetails :: UserId -> UserId -> m (Either Text UserDetails)

  getCounters :: UserId -> m (Either Text Counters)

  -- invites
  createInvite :: UserId -> Email -> m (Either CreateInviteError ())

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
  notifyEmailVerification :: User -> VerificationCode -> m ()
  notifyPasswordReset :: User -> ResetToken -> m ()
  notifyRequest :: User -> User -> m ()
  notifyRequestAccept :: User -> User -> m ()
  notifyInvite :: User -> Email -> m ()
  notifyNewAccountCreated :: Text -> Text -> m ()

class (Monad m) => SessionRepo m where
  newSession :: UserId -> m (Maybe SessionId)
  isSessionValid :: SessionId -> m (Maybe UserId)
  deleteSession :: SessionId -> m (Either LogoutError ())

class (Monad m) => ResetPasswordRepo m where
  newResetToken :: Email -> m (Either ForgotPasswordError ResetToken)
  checkResetToken :: Email -> ResetToken -> m Bool
  deleteResetToken :: Email -> m (Either ResetPasswordError ())

class (Monad m) => UserRepo m where
  selectUser :: UserId -> m (Either Text User)
  selectUserDetails :: UserId -> m (Either Text UserDetails)
  updateUserDetails :: UserId -> UserDetails -> m (Either Text ())
  selectDirectoryUsers :: UserId -> Text -> m (Either Text [DirectoryUser])
  selectDirectoryUsers2 :: UserId -> Text -> m (Either Text [DirectoryUser2])
  selectUsersCount :: m (Either Text Int)
  selectUserByEmail :: Email -> m (Either SelectUserByEmailError User)
  updateUserAvatarURL :: UserId -> Text -> m (Either Text ())

class (Monad m) => EmailRepo m where
  insertEmail :: UserId -> Email -> m (Either Text ())

class (Monad m) => RequestRepo m where
  insertRequest :: UserId -> UserId -> m (Either CreateRequestError ())
  getPendingSentRequests :: UserId -> m [RequestedUser]
  getPendingReceivedRequests :: UserId -> m [RequestingUser]
  updateRequestAccepted :: UserId -> UserId -> m (Either Text ())
  updateRequestIgnored :: UserId -> UserId -> m (Either Text ())
  selectSentRequest :: UserId -> UserId -> m (Maybe RequestedUser)
  selectReceivedRequest :: UserId -> UserId -> m (Maybe RequestingUser)
  getSentRequestsCount :: UserId -> m (Either Text Int)
  getReceivedRequestsCount :: UserId -> m (Either Text Int)
  deleteRequest :: UserId -> UserId -> m (Either Text ())

class (Monad m) => ContactRepo m where
  getContacts :: UserId -> m [Contact]
  getContactDetails :: UserId -> UserId -> m (Either Text UserDetails)
  getContactsCount :: UserId -> m (Either Text Int)

class (Monad m) => InviteRepo m where
  insertInvite :: UserId -> Email -> m (Either CreateInviteError ())
  selectInvitesSendersIds :: Email -> m (Either Text [UserId])
  deleteInvites :: Email -> m (Either Text ())

class (Monad m) => AvatarRepo m where
  storeAvatar :: Text -> LByteString -> m (Either Text ())
  deleteAvatar :: Text -> m (Either Text ())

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
  | CreateInviteErrorCountNotSelectUser Text
  | CreateInviteErrorCouldNotSelectUserByEmail Text
  | CreateInviteErrorCouldNotCreateInvite Text

data SelectUserByEmailError
  = SelectUserByEmailErrorNotFound
  | SelectUserByEmailMultipleResults Int
  | SelectUserByEmailErrorUnexpected Text

data UploadAvatarErrors
  = FileTooBig
  deriving (Show, Eq)
