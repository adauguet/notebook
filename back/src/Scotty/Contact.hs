module Scotty.Contact where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

fetchAll :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAll = do
  uId <- requestValidSession
  contacts <- lift $ fetchContacts uId
  json contacts

fetch :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  cuId <- requestValidSession
  uId <- UserId <$> param "id"
  res <- lift $ fetchContactDetails cuId uId
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls $ "could not fetch contact details: " <> err
      status status500
    Right details ->
      json details
