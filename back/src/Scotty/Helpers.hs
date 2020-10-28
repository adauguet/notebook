module Scotty.Helpers where

import ClassyPrelude hiding (delete)
import Data.Aeson
import Domain.Types
import Network.HTTP.Types.Status
import Web.Cookie
import Web.Scotty.Cookie
import Web.Scotty.Trans

parseCode :: (ScottyError e, MonadIO m) => ActionT e m VerificationCode
parseCode =
  rescueTo400 $ param "code"

parseEmail :: (ScottyError e, MonadIO m) => ActionT e m Email
parseEmail = do
  emailStr <- rescueTo400 $ param "email"
  case mkEmail emailStr of
    Left _ -> do
      status status400
      finish
    Right email ->
      return email

parse' :: (ScottyError e, MonadIO m, FromJSON a) => ActionT e m a
parse' = do
  result <- rescueTo400 jsonData
  return result

rescueTo400 :: (ScottyError e, MonadIO m) => ActionT e m a -> ActionT e m a
rescueTo400 action =
  rescue
    action
    ( \e -> do
        traceM $ unpack $ showError e
        status status400
        finish
    )

getSession :: (MonadIO m) => ActionT LText m (Email, SessionId)
getSession = do
  email <- getCookieParse "email" mkEmail
  sId <- getCookieOr "session_id" (status status400 >> finish)
  return (email, SessionId sId)

getCookieOr :: (Monad m, ScottyError e) => Text -> ActionT e m Text -> ActionT e m Text
getCookieOr key fallback = do
  res <- getCookie key
  case res of
    Just val ->
      return val
    Nothing ->
      fallback

getCookieParse :: (MonadIO m) => Text -> (Text -> Either b a) -> ActionT LText m a
getCookieParse key parse = do
  value <- getCookie key
  case fmap parse value of
    Just (Right a) ->
      return a
    _ -> do
      status status400
      finish

setCookieWith :: (Monad m, ScottyError e) => Text -> Text -> Bool -> ActionT e m ()
setCookieWith name value secure =
  setCookie $
    defaultSetCookie
      { setCookieName = encodeUtf8 name,
        setCookieValue = encodeUtf8 value,
        setCookieHttpOnly = True,
        setCookiePath = Just "/",
        setCookieMaxAge = Just 3600,
        setCookieDomain = Just "",
        setCookieSecure = secure
      }

expireCookie :: (Monad m, ScottyError e) => Text -> Text -> Bool -> ActionT e m ()
expireCookie name value secure =
  setCookie $
    defaultSetCookie
      { setCookieName = encodeUtf8 name,
        setCookieValue = encodeUtf8 value,
        setCookieHttpOnly = True,
        setCookiePath = Just "/",
        setCookieMaxAge = Nothing,
        setCookieDomain = Just "",
        setCookieSecure = secure
      }