module Scotty.Login where

import ClassyPrelude
import Data.Aeson hiding (json)
import qualified Domain.Types as D
import Network.HTTP.Types.Status
import Scotty.Config
import Scotty.Helpers
import Web.Scotty.Trans

login :: (ScottyError e, MonadIO m, D.AuthService m) => Config -> ActionT e m ()
login conf = do
  auth <- parse'
  res <- lift $ D.login auth
  case res of
    Left D.LoginErrorInvalidAuth ->
      status status400 >> finish
    Left D.LoginErrorEmailNotVerified ->
      status status403 >> finish
    Right (D.SessionId sId) -> do
      setCookieWith "email" (D.rawEmail $ D.authEmail auth) (configSecure conf)
      setCookieWith "session_id" sId (configSecure conf)
      status status200
      finish

connect :: (MonadIO m, D.AuthService m) => ActionT LText m ()
connect = do
  (email, sessionId) <- getSession
  res <- lift $ D.connect email sessionId
  case res of
    Left D.ConnectionErrorInvalidSessionId ->
      status status401 >> finish
    Right uId -> do
      json uId
      status status200
      finish

logout :: (MonadIO m, D.AuthService m) => Config -> ActionT LText m ()
logout conf = do
  (email, D.SessionId sId) <- getSession
  res <- lift $ D.logout email (D.SessionId sId)
  expireCookie "email" (D.rawEmail email) (configSecure conf)
  expireCookie "session_id" sId (configSecure conf)
  case res of
    Left D.LogoutErrorInvalidSession ->
      status status401 >> finish
    Left D.LogoutErrorUnknown ->
      status status500 >> finish
    Right _ ->
      status status200 >> finish

forgot :: (MonadIO m, D.AuthService m) => ActionT LText m ()
forgot = do
  email <- parse'
  res <- lift $ D.forgotPassword email
  case res of
    Left D.ForgotPasswordError ->
      status status500 >> finish
    Right _ ->
      status status200 >> finish

resetPassword :: (MonadIO m, D.AuthService m) => ActionT LText m ()
resetPassword = do
  d <- parse'
  res <-
    lift $
      D.resetPassword
        (resetPasswordDataEmail d)
        (resetPasswordDataPassword d)
        (resetPasswordDataToken d)
  case res of
    Left _ ->
      status status400 >> finish
    Right () ->
      status status200 >> finish

data ResetPasswordData = ResetPasswordData
  { resetPasswordDataEmail :: D.Email,
    resetPasswordDataPassword :: D.Password,
    resetPasswordDataToken :: D.ResetToken
  }
  deriving (Generic)

instance FromJSON ResetPasswordData where
  parseJSON = withObject "ResetPasswordData" $ \v ->
    ResetPasswordData
      <$> v .: "email"
      <*> v .: "password"
      <*> v .: "token"