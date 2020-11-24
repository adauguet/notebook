module Scotty.Request where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers (parse', requestSession, status')
import Web.Scotty.Trans

create :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
create = do
  (uId, _) <- requestSession
  r <- parse'
  res <- lift $ createRequest uId r
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not create request: " <> show e
      status' status500

fetchSent :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchSent = do
  (uId, _) <- requestSession
  res <- lift $ fetchAllRequestsSent uId
  json res

fetchReceived :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchReceived = do
  (uId, _) <- requestSession
  res <- lift $ fetchAllRequestsReceived uId
  json res

accept :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
accept = do
  (uId, _) <- requestSession
  rId <- parse'
  res <- lift $ setRequestAccepted uId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not accept request: " <> show e
      status' status500

ignore :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
ignore = do
  (uId, _) <- requestSession
  rId <- parse'
  res <- lift $ setRequestDenied uId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not accept request: " <> show e
      status' status500
