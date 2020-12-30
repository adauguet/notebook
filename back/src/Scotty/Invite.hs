module Scotty.Invite where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers (parse', requestValidSession)
import Web.Scotty.Trans

create :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
create = do
  uId <- requestValidSession
  rId <- parse'
  res <- lift $ createInvite uId rId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not create invite: " <> show e
      status status500

fetchSent :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchSent = do
  uId <- requestValidSession
  res <- lift $ fetchAllInvitesSent uId
  json res

fetchReceived :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchReceived = do
  uId <- requestValidSession
  res <- lift $ fetchAllInvitesReceived uId
  json res

accept :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
accept = do
  uId <- requestValidSession
  senderId <- parse'
  res <- lift $ setInviteAccepted uId senderId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not accept invite: " <> show e
      status status500

ignore :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
ignore = do
  uId <- requestValidSession
  senderId <- parse'
  res <- lift $ setInviteIgnored uId senderId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not accept invite: " <> show e
      status status500

cancel :: (AuthService m, KatipContext m) => ActionT LText m ()
cancel = do
  uId <- requestValidSession
  recipientId <- parse'
  res <- lift $ cancelInvite uId recipientId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not cancel invite: " <> show e
      status status500
