module Scotty.Contact where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

fetchAll :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAll = do
  (currentUserId, _) <- requestSession
  res <- lift $ fetchContacts currentUserId
  json res

fetch :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  (currentUserId, _) <- requestSession
  uId <- param "id"
  res <- lift $ fetchContactDetails currentUserId (UserId uId)
  case res of
    Left err -> do
      lift $ $(logTM) WarningS $ ls err
      status' status500
    Right details ->
      json details
