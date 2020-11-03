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

fetchAllBy :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAllBy = do
  (userId, _) <- requestSession
  res <- lift $ fetchAllRequestsBy userId
  json res

fetchAllReceived :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAllReceived = do
  (userId, _) <- requestSession
  res <- lift $ fetchAllRequestsReceived userId
  json res