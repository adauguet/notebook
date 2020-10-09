{-# LANGUAGE OverloadedStrings #-}

module HTTP (app, main) where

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
    auth <- jsonData
    json $ D.authEmail auth
  post "/user" $ do
    auth <- parseAndValidateAuth
    result <- lift $ register auth
    case result of
      Left D.RegistrationErrorIdNotReturned ->
        status status500
      Left D.RegistrationErrorUnknown ->
        status status500
      Left D.RegistrationErrorEmailTaken ->
        status status400
      Right _ -> do
        status status200

parseAndValidateAuth :: (ScottyError e, MonadIO m, FromJSON a) => ActionT e m a
parseAndValidateAuth = do
  result <-
    jsonData `rescue` \_ -> do
      status status400
      finish
  return result
