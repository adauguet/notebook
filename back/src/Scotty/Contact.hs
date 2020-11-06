module Scotty.Contact where

import ClassyPrelude
import Domain.Types
import Katip
import Scotty.Helpers (requestSession)
import Web.Scotty.Trans

fetchAccepted :: (MonadIO m, AuthService m, KatipContext m) => ActionT LText m ()
fetchAccepted = do
  (userId, _) <- requestSession
  res <- lift $ fetchContacts userId
  json res
