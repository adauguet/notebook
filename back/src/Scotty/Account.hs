module Scotty.Account where

import ClassyPrelude hiding (delete)
import Data.Aeson
import qualified Domain.Types as D
import Network.HTTP.Types.Status
import Scotty.Config
import Scotty.Helpers
import Web.Scotty.Trans

create :: (MonadIO m, D.AuthService m) => ActionT LText m ()
create = do
  auth <- parse'
  result <- lift $ D.register auth
  case result of
    Left (D.RegistrationErrorUnknown _) ->
      status' status500
    Left D.RegistrationErrorEmailTaken ->
      status' status403
    Right _ -> do
      status' status200

delete :: (MonadIO m, D.AuthService m) => Config -> ActionT LText m ()
delete conf = do
  -- expire session
  (email_, D.SessionId sessionId) <- getSession
  let secure = configSecure conf
  expireCookie "email" (D.rawEmail email_) secure
  expireCookie "session_id" sessionId secure

  -- delete account and session
  auth <- parse'
  result <- lift $ D.deleteAccount auth

  case result of
    Left D.AccountDeletionErrorInvalidAccount ->
      status' status400
    Left D.AccountDeletionErrorUnknown ->
      status' status500
    Left D.AccountDeletionErrorDeleteSessionError ->
      status' status500
    Right () ->
      status' status200

verifyEmail :: (MonadIO m, D.AuthService m) => ActionT LText m ()
verifyEmail = do
  data' <- parse'
  result <- lift $ D.verifyEmail (email data') (vCode data')
  case result of
    Left _ ->
      status' status400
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