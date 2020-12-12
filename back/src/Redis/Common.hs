module Redis.Common where

import ClassyPrelude
import Data.Has
import Database.Redis
import Katip

type State = Connection

type RE r m = (Has State r, MonadIO m, MonadReader r m, KatipContext m)

withState :: (State -> IO a) -> IO a
withState action = do
  connection <- checkedConnect defaultConnectInfo
  action connection

withConnection :: RE r m => Redis b -> m b
withConnection action = do
  connection <- asks getter
  liftIO $ runRedis connection action
