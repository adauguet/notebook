module Scotty.User
  ( getUsers,
    getCurrentUser,
  )
where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

getUsers :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getUsers = do
  _ <- getSession
  res <- lift $ D.getUsers
  case res of
    Left _ -> do
      lift $ $(logTM) WarningS "Could not get users"
      status' status500
    Right users -> do
      status status200
      json users

getCurrentUser :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getCurrentUser = do
  (userId, _) <- getSession
  res <- lift $ D.getUser userId
  case res of
    Left _ -> do
      lift $ $(logTM) InfoS "Could not get user"
      status' status404
    Right user -> do
      status status200
      json user