module Scotty.Contact where

import ClassyPrelude
import Domain.Types
import Katip
import Scotty.Helpers
import Web.Scotty.Trans
import Network.HTTP.Types.Status

fetchAll :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAll = do
  uId <- requestValidSession
  result <- lift $ fetchContacts uId
  case result of
    Left e -> do
      lift $ logLocM WarningS $ "Could not fetch contacts: " <> ls (show e)
      status status500
    Right contacts ->
      json $ sort contacts
