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
      status status500 >> finish
    Left D.RegistrationErrorEmailTaken ->
      status status403 >> finish
    Right _ -> do
      status status200 >> finish

delete :: (MonadIO m, D.AuthService m) => Config -> ActionT LText m ()
delete conf = do
  -- expire session
  (email_, D.SessionId sId) <- getSession
  expireCookie "email" (D.rawEmail email_) (configSecure conf)
  expireCookie "session_id" sId (configSecure conf)

  -- delete account and session
  auth <- parse'
  result <- lift $ D.deleteAccount auth

  case result of
    Left D.AccountDeletionErrorInvalidAccount ->
      status status400 >> finish
    Left D.AccountDeletionErrorUnknown ->
      status status500 >> finish
    Left D.AccountDeletionErrorDeleteSessionError ->
      status status500 >> finish
    Right () ->
      status status200 >> finish

verifyEmail :: (MonadIO m, D.AuthService m) => ActionT LText m ()
verifyEmail = do
  data' <- parse'
  result <- lift $ D.verifyEmail (email data') (vCode data')
  case result of
    Left _ ->
      status status400 >> finish
    Right () ->
      status status200 >> finish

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