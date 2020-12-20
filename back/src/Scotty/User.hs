module Scotty.User where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

getUserDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getUserDetails = do
  (userId, _) <- requestSession
  res <- lift $ D.getUserDetails userId
  case res of
    Left _ -> do
      lift $ logLocM InfoS "Could not get user"
      status' status404
    Right user -> do
      status status200
      json user

putUserDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
putUserDetails = do
  (userId, _) <- requestSession
  details <- parse'
  res <- lift $ D.setUserDetails userId details
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update user: " <> ls err
    Right _ ->
      status' status200

search :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search = do
  (currentUserId, _) <- requestSession
  query <- param "query"
  users <- lift $ D.searchUsers currentUserId query
  status status200
  json users

search_ :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search_ = do
  (currentUserId, _) <- requestSession
  query <- param "query"
  res <- lift $ D.searchDirectory currentUserId query
  case res of
    Left t ->
      lift $ logLocM WarningS $ ls $ "could not search for users: " <> t
    Right users ->
      json users

-- status' status200

fetch :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  (currentUserId, _) <- requestSession
  userId <- param "id"
  res <- lift $ D.fetchPerson currentUserId (D.UserId userId)
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status' status500
    Right person -> do
      status status200
      json person

getCounters :: (D.AuthService m, KatipContext m) => ActionT LText m ()
getCounters = do
  (currentUserId, _) <- requestSession
  res <- lift $ D.getCounters currentUserId
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status' status500
    Right counters -> do
      status status200
      json counters