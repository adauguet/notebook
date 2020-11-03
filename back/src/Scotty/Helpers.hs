module Scotty.Helpers where

import ClassyPrelude hiding (delete)
import Data.Aeson
import Data.Time.Clock
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Text.Read (reads)
import Web.Cookie
import Web.Scotty.Cookie
import Web.Scotty.Trans

parseCode :: (ScottyError e, MonadIO m, KatipContext m) => ActionT e m D.VerificationCode
parseCode =
  rescueTo400 $ param "code"

parseEmail :: (ScottyError e, MonadIO m, KatipContext m) => ActionT e m D.Email
parseEmail = do
  emailStr <- rescueTo400 $ param "email"
  case D.mkEmail emailStr of
    Left msg -> do
      lift $ $(logTM) WarningS $ "Could not parse email: " <> ls msg
      status' status400
    Right email ->
      return email

parse' :: (ScottyError e, MonadIO m, FromJSON a, KatipContext m) => ActionT e m a
parse' = do
  result <- rescueTo400 jsonData
  return result

rescueTo400 :: (ScottyError e, MonadIO m, KatipContext m) => ActionT e m a -> ActionT e m a
rescueTo400 action =
  rescue
    action
    ( \e -> do
        lift $ $(logTM) WarningS $ ls $ showError e
        status' status400
    )

requestSession :: (MonadIO m, KatipContext m) => ActionT LText m (D.UserId, D.SessionId)
requestSession = do
  userId <- getCookieParse "id" read'
  sId <- getCookie' "session_id"
  return (D.UserId userId, D.SessionId sId)

read' :: Text -> Either Text Int
read' value =
  case readMaybe (unpack value) of
    Just int ->
      Right int
    Nothing ->
      Left "Could not parse int"

readMaybe :: Read a => String -> Maybe a
readMaybe s = case reads s of
  [(val, "")] -> Just val
  _ -> Nothing

status' :: (Monad m, ScottyError e) => Status -> ActionT e m b
status' s = status s >> finish

-- cookies

getCookie' :: (Monad m, ScottyError e, KatipContext m) => Text -> ActionT e m Text
getCookie' key = do
  res <- getCookie key
  case res of
    Just val ->
      return val
    Nothing -> do
      lift $ $(logTM) InfoS $ "Could not get cookie " <> ls key
      status' status400

getCookieParse :: (MonadIO m, KatipContext m) => Text -> (Text -> Either Text a) -> ActionT LText m a
getCookieParse key parse = do
  value <- getCookie' key
  case parse value of
    Right a ->
      return a
    Left e -> do
      lift $ $(logTM) InfoS $ "Could not parse cookie " <> ls key <> ": " <> ls e
      status' status400

expireCookie :: (Monad m, ScottyError e) => Text -> Text -> Bool -> ActionT e m ()
expireCookie name value secure =
  setCookie' name value Nothing secure

setCookie'' :: (Monad m, ScottyError e) => Text -> Text -> DiffTime -> Bool -> ActionT e m ()
setCookie'' name value age secure =
  setCookie' name value (Just age) secure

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