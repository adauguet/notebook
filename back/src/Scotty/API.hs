{-# LANGUAGE ScopedTypeVariables #-}

module Scotty.API (app, main) where

import ClassyPrelude
import Domain.Types
import Network.HTTP.Types.Status
import Network.Wai (Application, Middleware, Response)
import Network.Wai.Handler.Warp
import Network.Wai.Middleware.Cors
import Scotty.Config
import Web.Cookie
import Web.Scotty.Cookie
import Web.Scotty.Trans

type API r m = (MonadIO m, AuthService m)

main :: API r m => Config -> (m Response -> IO Response) -> IO ()
main config runner =
  app config runner >>= run (configPort config)

app :: API r m => Config -> (m Response -> IO Response) -> IO Application
app config runner = do
  scottyAppT runner (routes config)

routes :: API r m => Config -> ScottyT LText m ()
routes conf = do
  middleware corsMiddleware

  get "/health" $ do
    status status200

  post "/account" $ do
    auth <- parseAndValidateAuth
    result <- lift $ register auth
    case result of
      Left (RegistrationErrorUnknown _) ->
        status status500
      Left RegistrationErrorEmailTaken ->
        status status403
      Right _ -> do
        status status200

  get "/account/verify" $ do
    code <- parseCode
    email <- parseEmail
    result <- lift $ verifyEmail email code
    case result of
      Left _ ->
        status status400
      Right () ->
        status status200

  post "/login" $ do
    auth <- parseAndValidateAuth
    result <- lift $ login auth
    case result of
      Left LoginErrorInvalidAuth ->
        status status400
      Left LoginErrorEmailNotVerified ->
        status status403
      Right (SessionId sId) -> do
        setCookieWith "session_id" sId (configSecure conf)
        setCookieWith "email" (rawEmail . authEmail $ auth) (configSecure conf)
        status status200

  get "/login" $ do
    mSessionId <- getCookie "session_id"
    email <- getCookieParse "email" mkEmail
    case mSessionId of
      Just sId -> do
        res <- lift $ connect email (SessionId sId)
        case res of
          Left ConnectionErrorInvalidSessionId ->
            status status401
          Right uId -> do
            json uId
            status status200
      _ ->
        status status400

getCookieParse :: (MonadIO m) => Text -> (Text -> Either b a) -> ActionT LText m a
getCookieParse key parse = do
  value <- getCookie key
  case fmap parse value of
    Just (Right a) ->
      return a
    _ -> do
      status status400
      finish

corsMiddleware :: Middleware
corsMiddleware =
  cors $ \_ ->
    Just $
      simpleCorsResourcePolicy
        { corsOrigins = Just (["http://localhost:8000"], True),
          corsRequestHeaders = ["Origin", "Content-Length", "Content-Type", "authorization"]
        }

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

parseAndValidateAuth :: (ScottyError e, MonadIO m) => ActionT e m Auth
parseAndValidateAuth = do
  result <- rescueTo400 jsonData
  return result

rescueTo400 :: (ScottyError e, MonadIO m) => ActionT e m a -> ActionT e m a
rescueTo400 action = rescue action (\_ -> status status400 >> finish)

-- create account / verify email
-- login / forgot password
-- delete account
