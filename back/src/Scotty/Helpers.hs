module Scotty.Helpers where

import ClassyPrelude hiding (delete)
import Data.Aeson
import Data.Time.Clock
import Domain.Types
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Web.Cookie
import Web.Scotty.Cookie
import Web.Scotty.Trans

parse' :: (ScottyError e, FromJSON a, KatipContext m) => ActionT e m a
parse' = do rescueTo400 jsonData

rescueTo400 :: (ScottyError e, MonadIO m, KatipContext m) => ActionT e m a -> ActionT e m a
rescueTo400 action =
  rescue
    action
    ( \e -> do
        lift $ logLocM WarningS $ ls $ showError e
        status status400
        finish
    )

getSession :: (MonadIO m, KatipContext m) => ActionT LText m D.SessionId
getSession =
  D.SessionId <$> getCookie' "session_id"

requestValidSession :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m D.CurrentUserId
requestValidSession = do
  sessionId <- D.SessionId <$> getCookie' "session_id"
  res <- lift $ authenticate sessionId
  case res of
    Left err -> do
      lift $ logLocM InfoS $ ls $ "Could not validate session " <> tshow sessionId <> ": " <> err
      status status401
      finish
    Right uId ->
      return uId

-- cookies

getCookie' :: (Monad m, ScottyError e, KatipContext m) => Text -> ActionT e m Text
getCookie' key = do
  res <- getCookie key
  case res of
    Just val ->
      return val
    Nothing -> do
      lift $ logLocM InfoS $ "Could not get cookie " <> ls key
      status status400
      finish

getCookieParse :: (MonadIO m, KatipContext m) => Text -> (Text -> Either Text a) -> ActionT LText m a
getCookieParse key parse = do
  value <- getCookie' key
  case parse value of
    Right a ->
      return a
    Left e -> do
      lift $ logLocM InfoS $ "Could not parse cookie " <> ls key <> ": " <> ls e
      status status400
      finish

expireCookie :: (Monad m, ScottyError e) => Text -> Text -> Bool -> ActionT e m ()
expireCookie name value = setCookie' name value Nothing

setCookie'' :: (Monad m, ScottyError e) => Text -> Text -> DiffTime -> Bool -> ActionT e m ()
setCookie'' name value age = setCookie' name value (Just age)

setCookie' :: (Monad m, ScottyError e) => Text -> Text -> Maybe DiffTime -> Bool -> ActionT e m ()
setCookie' name value maxAge secure =
  setCookie $
    defaultSetCookie
      { setCookieName = encodeUtf8 name,
        setCookieValue = encodeUtf8 value,
        setCookieHttpOnly = True,
        setCookiePath = Just "/",
        setCookieMaxAge = maxAge,
        setCookieDomain = Just "",
        setCookieSecure = secure
      }