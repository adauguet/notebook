module Scotty.Person where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

getAll :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getAll = do
  (userId, _) <- requestSession
  persons <- lift $ D.getPersons userId
  status status200
  json persons