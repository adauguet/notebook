module Redis.Main where

import ClassyPrelude
import Data.Has
import Database.Redis
import Domain.Types

type State = Connection

type RE r m = (Has State r, MonadIO m, MonadReader r m)

-- used to instantiate the service
withState :: (State -> IO a) -> IO a
withState action = do
  connection <- checkedConnect defaultConnectInfo
  action connection

withConnection :: RE r m => Redis b -> m b
withConnection action = do
  connection <- asks getter
  liftIO $ runRedis connection action

newSession :: RE r m => Email -> SessionId -> m (Maybe SessionId)
newSession email (SessionId sId) = do
  withConnection $ do
    res <- sadd (sessionIDsKey email) [encodeUtf8 sId]
    case res of
      Left _ ->
        return Nothing
      Right 1 ->
        return $ Just $ SessionId sId
      Right _ ->
        return Nothing

isSessionValid :: RE r m => Email -> SessionId -> m (Maybe Bool)
isSessionValid email (SessionId sId) =
  withConnection $ do
    res <- sismember (sessionIDsKey email) (encodeUtf8 sId)
    case res of
      Left _ ->
        return Nothing
      Right b ->
        return $ Just b

sessionIDsKey :: Email -> ByteString
sessionIDsKey email =
  "user:" ++ (encodeUtf8 $ rawEmail email) ++ ":session_ids"
