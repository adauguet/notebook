module PostgreSQL.Common where

import ClassyPrelude hiding (catch)
import Control.Exception.Safe
import Data.Has
import Database.PostgreSQL.Simple
import Katip
import PostgreSQL.Config

type State = Connection

type PG r m = (Has State r, MonadIO m, MonadReader r m, KatipContext m, MonadCatch m)

withState :: Config -> (State -> IO a) -> IO a
withState (Config database user password) action = do
  conn <-
    connect $
      defaultConnectInfo
        { connectUser = user,
          connectPassword = password,
          connectDatabase = database
        }
  action conn

withConn :: PG r m => (Connection -> IO a) -> m a
withConn action = do
  connection <- asks getter
  liftIO $ action connection

withTrans :: PG r m => (Connection -> IO a) -> m a
withTrans action = do
  connection <- asks getter
  liftIO $ withTransaction connection $ action connection