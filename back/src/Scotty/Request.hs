module Scotty.Request where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers (parse', requestSession, status')
import Web.Scotty.Trans

create :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
create = do
  (userId, _) <- requestSession
  r <- parse'
  res <- lift $ createRequest userId r
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not create request: " <> show e
      status' status500

fetchSent :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchSent = do
  (userId, _) <- requestSession
  res <- lift $ fetchAllRequestsSent userId
  json res

fetchReceived :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchReceived = do
  (userId, _) <- requestSession
  res <- lift $ fetchAllRequestsReceived userId
  json res

accept :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
accept = do
  (userId, _) <- requestSession
  rId <- parse'
  res <- lift $ setRequestAccepted userId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not accept request: " <> show e
      status' status500

deny :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
deny = do
  (userId, _) <- requestSession
  rId <- parse'
  res <- lift $ setRequestDenied userId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ $(logTM) WarningS $ ls $ "Could not accept request: " <> show e
      status' status500

fetchAccepted :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAccepted = do
  (userId, _) <- requestSession
  res <- lift $ fetchAcceptedRequests userId
  json res
