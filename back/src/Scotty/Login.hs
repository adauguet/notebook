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
    Left D.LoginErrorInvalidEmail -> do
      lift $ logLocM InfoS "Could not login: invalid auth"
      status status400
    Left D.LoginErrorInvalidPassword -> do
      lift $ logLocM InfoS "Could not login: invalid password"
      status status400
    Left D.LoginErrorCouldNotCreateSession -> do
      lift $ logLocM WarningS "Could not create session"
      status status500
    Left D.LoginErrorEmailNotVerified -> do
      lift $ logLocM InfoS "Could not login: email not verified"
      status status403
    Right (currentUserDetails, D.SessionId sessionId) -> do
      let isSecure = configSecure conf
      setCookie'' "session_id" sessionId (3600 * 24 * 7) isSecure
      status status200
      json currentUserDetails

connect :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
connect = do
  uId <- requestValidSession
  res <- lift $ D.getCurrentUserDetails uId
  case res of
    Left err -> do
      lift $ logLocM InfoS $ ls $ "Could not connect: " <> err
      status status401
    Right user -> do
      status status200
      json user

logout :: (MonadIO m, D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
logout conf = do
  uId <- requestValidSession
  (D.SessionId sId) <- getSession
  res <- lift $ D.logout uId (D.SessionId sId)

  -- expire session
  let secure = configSecure conf
  expireCookie "session_id" sId secure

  case res of
    Left D.LogoutErrorUnknown -> do
      lift $ logLocM WarningS "Could not logout: error unknown"
      status status500
    Left D.LogoutErrorCouldNotDeleteSession -> do
      lift $ logLocM InfoS "Could not logout: could not delete session"
    Right _ ->
      status status200

forgot :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
forgot = do
  email <- parse'
  res <- lift $ D.forgotPassword email
  case res of
    Left D.ForgotPasswordErrorCouldNotCreateResetToken -> do
      lift $ logLocM WarningS "Could not create reset token"
      status status500
    Left D.ForgotPasswordErrorCouldNotSelectUser -> do
      lift $ logLocM WarningS "Could not select user by email"
      status status500
    Right _ ->
      status status200

resetPassword :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
resetPassword = do
  d <- parse'
  res <- lift $ D.resetPassword d
  case res of
    Left resetPasswordError -> do
      lift $ logLocM WarningS $ ls $ "Could not reset token: " <> tshow resetPasswordError
      status status400
    Right () ->
      status status200
