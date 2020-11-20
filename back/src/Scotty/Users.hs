module Scotty.Users where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

search :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search = do
  (currentUserId, _) <- requestSession
  query <- param "query"
  users <- lift $ D.searchUsers currentUserId query
  status status200
  json users

fetch :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  (currentUserId, _) <- requestSession
  userId <- param "id"
  res <- lift $ D.fetchPerson currentUserId (D.UserId userId)
  case res of
    Left err -> do
      lift $ $(logTM) WarningS $ ls err
      status' status500
    Right person -> do
      status status200
      json person