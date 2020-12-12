module Scotty.Login where

import ClassyPrelude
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
      lift $ logLocM InfoS "Could not login: invalid auth"
      status' status400
    Left D.LoginErrorEmailNotVerified -> do
      lift $ logLocM InfoS "Could not login: email not verified"
      status' status403
    Right (currentUser, D.SessionId sessionId) -> do
      let secure = configSecure conf
          (D.UserId uId) = D.currentUserId currentUser
      setCookie'' "user_id" (tshow uId) 3600 secure
      setCookie'' "session_id" sessionId 3600 secure
      status status200
      json currentUser

connect :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
connect = do
  (userId, sessionId) <- requestSession
  res <- lift $ D.connect userId sessionId
  case res of
    Left D.ConnectionErrorInvalidSessionId -> do
      lift $ logLocM InfoS "Could not connect: invalid session ID"
      status' status401
    Right user -> do
      status status200
      json user

logout :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
logout conf = do
  (D.UserId userId, D.SessionId sId) <- requestSession
  res <- lift $ D.logout (D.UserId userId) (D.SessionId sId)
  let secure = configSecure conf
  expireCookie "user_id" (tshow userId) secure
  expireCookie "session_id" sId secure
  case res of
    Left D.LogoutErrorInvalidSession -> do
      lift $ logLocM InfoS "Could not logout: invalid session"
      status' status401
    Left D.LogoutErrorUnknown -> do
      lift $ logLocM WarningS "Could not logout: error unknown"
      status' status500
    Right _ ->
      status' status200

forgot :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
forgot = do
  email <- parse'
  res <- lift $ D.forgotPassword email
  case res of
    Left D.ForgotPasswordErrorCouldNotCreateResetToken -> do
      lift $ logLocM WarningS "Could not create reset token"
      status' status500
    Right _ ->
      status' status200

resetPassword :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
resetPassword = do
  d <- parse'
  res <- lift $ D.resetPassword d
  case res of
    Left resetPasswordError -> do
      lift $ logLocM WarningS $ ls $ "Could not reset token: " <> tshow resetPasswordError
      status' status400
    Right () ->
      status' status200
