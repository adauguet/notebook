module Scotty.Invite where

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
  res <- lift $ createInvite uId r
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not create invite: " <> show e
      status' status500

fetchSent :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchSent = do
  (uId, _) <- requestSession
  res <- lift $ fetchAllInvitesSent uId
  json res

fetchReceived :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchReceived = do
  (uId, _) <- requestSession
  res <- lift $ fetchAllInvitesReceived uId
  json res

accept :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
accept = do
  (uId, _) <- requestSession
  rId <- parse'
  res <- lift $ setInviteAccepted uId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not accept invite: " <> show e
      status' status500

ignore :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
ignore = do
  (uId, _) <- requestSession
  rId <- parse'
  res <- lift $ setInviteIgnored uId rId
  case res of
    Right _ ->
      status' status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not accept invite: " <> show e
      status' status500
