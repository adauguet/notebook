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
      lift $ $(logTM) WarningS $ "Error unknown" <> ls (show e)
      status' status500
    Left D.RegistrationErrorEmailTaken -> do
      lift $ $(logTM) InfoS "Email taken"
      status' status403
    Left (D.RegistrationErrorSqlError err) -> do
      lift $ $(logTM) WarningS $ "Coult not register user: " <> ls err
      status' status500
    Right _ -> do
      status' status200

delete :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
delete conf = do
  -- expire session
  (D.UserId userId, D.SessionId sessionId) <- requestSession
  let secure = configSecure conf
  expireCookie "id" (tshow userId) secure
  expireCookie "session_id" sessionId secure

  -- delete account and session
  auth <- parse'
  result <- lift $ D.deleteAccount (D.UserId userId) auth

  case result of
    Left D.AccountDeletionErrorInvalidAuth -> do
      lift $ $(logTM) WarningS "Auth is invalid"
      status' status400
    Left D.AccountDeletionErrorInvalidAccount -> do
      lift $ $(logTM) WarningS "Account is invalid"
      status' status400
    Left (D.AccountDeletionErrorUnknown err) -> do
      lift $ $(logTM) WarningS $ "Error unknown: " ++ ls err
      status' status500
    Left D.AccountDeletionErrorDeleteSessionError -> do
      lift $ $(logTM) WarningS "Delete session error"
      status' status500
    Right () ->
      status' status200

verifyEmail :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
verifyEmail = do
  data' <- parse'
  result <- lift $ D.verifyEmail (email data') (vCode data')
  case result of
    Left e -> do
      let (msg, code) = case e of
            D.EmailVerificationErrorInvalidCode ->
              ("Invalid code", status400)
            D.EmailVerificationErrorInvalidEmail ->
              ("Invalid email", status400)
            D.EmailVerificationErrorEmailAlreadyVerified ->
              ("Email already verified", status400)
            D.EmailVerificationErrorUnknown t ->
              ("Error unknown" <> t, status500)
      lift $ $(logTM) WarningS $ ls msg
      status' code
    Right () ->
      status' status200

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