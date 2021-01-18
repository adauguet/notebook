module Scotty.Account where

import ClassyPrelude hiding (delete)
import Data.Aeson
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Config
import Scotty.Helpers
import Web.Scotty.Trans

create :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
create = do
  accountData <- parse'
  result <- lift $ D.register accountData
  case result of
    Left (D.RegistrationErrorUnknown e) -> do
      lift $ logLocM WarningS $ "Error unknown" <> ls (show e)
      status status500
    Left D.RegistrationErrorEmailTaken -> do
      lift $ logLocM InfoS "Email taken"
      status status403
    Left (D.RegistrationErrorSqlError err) -> do
      lift $ logLocM WarningS $ "Coult not register user: " <> ls err
      status status500
    Left (D.RegistrationErrorCouldNotSelectInvites err) -> do
      lift $ logLocM WarningS $ "Could not register user: could not select invites: " <> ls err
      status status500
    Left (D.RegistrationErrorCouldNotDeleteInvites err) -> do
      lift $ logLocM WarningS $ "Could not register user: could not delete invites: " <> ls err
      status status500
    Left (D.RegistrationErrorCouldNotSelectUser err) -> do
      lift $ logLocM WarningS $ "Could not register user: could not select user:" <> ls err
      status status500
    Right _ -> do
      status status200

delete :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
delete conf = do
  uId <- requestValidSession
  -- expire session
  D.SessionId sessionId <- getSession
  let secure = configSecure conf
  expireCookie "session_id" sessionId secure

  -- delete account and session
  auth <- parse'
  result <- lift $ D.deleteAccount uId (D.SessionId sessionId) auth

  case result of
    Left D.AccountDeletionErrorInvalidAuth -> do
      lift $ logLocM WarningS "Auth is invalid"
      status status400
    Left D.AccountDeletionErrorInvalidAccount -> do
      lift $ logLocM WarningS "Account is invalid"
      status status400
    Left (D.AccountDeletionErrorUnknown err) -> do
      lift $ logLocM WarningS $ "Error unknown: " ++ ls err
      status status500
    Left D.AccountDeletionErrorDeleteSessionError -> do
      lift $ logLocM WarningS "Delete session error"
      status status500
    Right () ->
      status status200

verifyEmail :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
verifyEmail = do
  data' <- parse'
  result <- lift $ D.verifyEmail (email data') (vCode data')
  case result of
    Left D.EmailVerificationErrorInvalidCode -> do
      lift $ logLocM WarningS "could not verify email: invalid code"
      status status400
    Left D.EmailVerificationErrorInvalidEmail -> do
      lift $ logLocM WarningS "could not verify email: invalid email"
      status status400
    Left D.EmailVerificationErrorEmailAlreadyVerified -> do
      lift $ logLocM WarningS "could not verify email: email already verified"
      status status400
    Left (D.EmailVerificationErrorUnknown t) -> do
      lift $ logLocM WarningS $ ls $ "could not verify email: error unknown: " <> t
      status status500
    Right () ->
      status status200

data EmailVerificationData = EmailVerificationData
  { email :: D.Email,
    vCode :: D.VerificationCode
  }
  deriving (Show, Eq, Generic)

instance FromJSON EmailVerificationData where
  parseJSON = withObject "EmailVerificationData" $ \v ->
    EmailVerificationData
      <$> v .: "email"
      <*> v .: "code"