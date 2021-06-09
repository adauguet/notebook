module Scotty.ContactDetails where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

fetchAll :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetchAll = do
  uId <- requestValidSession
  contacts <- lift $ D.fetchDetailedContacts uId
  json contacts

fetch :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  cuId <- requestValidSession
  uId <- D.UserId <$> param "id"
  res <- lift $ D.fetchContactDetails cuId uId
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls $ "could not fetch contact details: " <> err
      status status500
    Right details ->
      json details
