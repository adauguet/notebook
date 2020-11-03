module Scotty.User
  ( getCurrentUser,
  )
where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

getCurrentUser :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getCurrentUser = do
  (userId, _) <- requestSession
  res <- lift $ D.getUser userId
  case res of
    Left _ -> do
      lift $ $(logTM) InfoS "Could not get user"
      status' status404
    Right user -> do
      status status200
      json user