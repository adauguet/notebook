module Scotty.Users where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

search :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search = do
  currentUserId <- requestValidSession
  query <- param "query"
  res <- lift $ D.searchDirectory currentUserId query
  case res of
    Left t ->
      lift $ logLocM WarningS $ ls $ "could not search for users: " <> t
    Right users ->
      json users

search2 :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search2 = do
  currentUserId <- requestValidSession
  query <- param "query"
  res <- lift $ D.searchDirectory2 currentUserId query
  case res of
    Left t ->
      lift $ logLocM WarningS $ ls $ "could not search for users: " <> t
    Right users ->
      json users

fetch :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  currentUserId <- requestValidSession
  userId <- param "id"
  res <- lift $ D.fetchPerson currentUserId (D.UserId userId)
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status status500
    Right person -> do
      status status200
      json person