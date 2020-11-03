module Scotty.Login where

import ClassyPrelude
import Data.Aeson hiding (json)
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Config
import Scotty.Helpers
import Web.Scotty.Trans

login :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
login conf = do
  auth <- parse'
  res <- lift $ D.login auth
  case res of
    Left D.LoginErrorInvalidAuth -> do
      lift $ $(logTM) InfoS $ "Could not login: invalid auth"
      status' status400
    Left D.LoginErrorEmailNotVerified -> do
      lift $ $(logTM) InfoS $ "Could not login: email not verified"
      status' status403
    Right (D.UserId userId, user, D.SessionId sessionId) -> do
      let secure = (configSecure conf)
          email = D.rawEmail $ D.authEmail auth
      setCookie'' "id" (tshow userId) 3600 secure
      setCookie'' "email" email 3600 secure
      setCookie'' "session_id" sessionId 3600 secure
      status status200
      json user

connect :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
connect = do
  (email, sessionId) <- requestSession
  res <- lift $ D.connect email sessionId
  case res of
    Left D.ConnectionErrorInvalidSessionId -> do
      lift $ $(logTM) InfoS "Could not connect: invalid session ID"
      status' status401
    Right user -> do
      status status200
      json user

logout :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
logout conf = do
  (D.UserId userId, D.SessionId sId) <- requestSession
  res <- lift $ D.logout (D.UserId userId) (D.SessionId sId)
  let secure = configSecure conf
  expireCookie "id" (tshow userId) secure
  expireCookie "session_id" sId secure
  case res of
    Left D.LogoutErrorInvalidSession -> do
      lift $ $(logTM) InfoS "Could not logout: invalid session"
      status' status401
    Left D.LogoutErrorUnknown -> do
      lift $ $(logTM) InfoS "Could not logout: error unknown"
      status' status500
    Right _ ->
      status' status200

forgot :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
forgot = do
  email <- parse'
  res <- lift $ D.forgotPassword email
  case res of
    Left D.ForgotPasswordErrorCouldNotCreateResetToken ->
      status' status500
    Right _ ->
      status' status200

resetPassword :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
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
      status' status400
    Right () ->
      status' status200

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