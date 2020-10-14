{-# LANGUAGE ScopedTypeVariables #-}

module API (app, main) where

import ClassyPrelude
import Data.Aeson hiding (json)
import Domain.Auth
import qualified Domain.Auth as D
import Network.HTTP.Types.Status
import Network.Wai
import Network.Wai.Handler.Warp
import Web.Scotty.Trans

main :: (MonadIO m, AuthService m) => Int -> (m Response -> IO Response) -> IO ()
main port runner =
  app runner >>= run port

app :: (MonadIO m, AuthService m) => (m Response -> IO Response) -> IO Application
app runner = scottyAppT runner routes

routes :: (MonadIO m, AuthService m) => ScottyT LText m ()
routes = do
  get "/health" $ do
    status status200

  post "/account" $ do
    auth <- parseAndValidateAuth
    result <- lift $ register auth
    case result of
      Left (D.RegistrationErrorUnknown _) ->
        status status500
      Left D.RegistrationErrorEmailTaken ->
        status status400
      Right _ -> do
        status status200

  get "/account/verify" $ do
    code <- parseCode
    email <- parseEmail
    result <- lift $ verifyEmail email code
    case result of
      Left D.EmailVerificationErrorInvalidCode ->
        status status400
      Right () ->
        status status200

parseCode :: (ScottyError e, MonadIO m) => ActionT e m D.VerificationCode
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

parseAndValidateAuth :: (ScottyError e, MonadIO m, FromJSON a) => ActionT e m a
parseAndValidateAuth = do
  result <- rescueTo400 jsonData
  return result

rescueTo400 :: (ScottyError e, MonadIO m) => ActionT e m a -> ActionT e m a
rescueTo400 action =
  rescue
    action
    ( \_ -> do
        status status400
        finish
    )

-- create account / verify email
-- login / forgot password
-- delete account
