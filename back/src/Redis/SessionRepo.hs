module Redis.SessionRepo where

import ClassyPrelude
import Data.Text.Read
import Database.Redis
import qualified Domain.Types as D
import Redis.Common
import Text.StringRandom

-- SessionRepo

newSession :: RE r m => D.CurrentUserId -> m (Maybe D.SessionId)
newSession (D.CurrentUserId uId) = do
  sId <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res <- setex (encodeUtf8 sId) (3600 * 24 * 7) (encodeUtf8 $ tshow uId)
    case res of
      Right Ok -> do
        return $ Just $ D.SessionId sId
      _ -> do
        return Nothing

isSessionValid :: RE r m => D.SessionId -> m (Maybe D.CurrentUserId)
isSessionValid (D.SessionId sId) =
  withConnection $ do
    res <- get (encodeUtf8 sId)
    case res of
      Right (Just uId) ->
        return $ decodeCurrentUserId uId
      Right Nothing -> do
        return Nothing
      Left _ -> do
        return Nothing

decodeCurrentUserId :: ByteString -> Maybe D.CurrentUserId
decodeCurrentUserId bs =
  case decimal $ decodeUtf8 bs of
    Left _ ->
      Nothing
    Right (i, "") ->
      Just $ D.CurrentUserId i
    Right _ ->
      Nothing

deleteSession :: RE r m => D.SessionId -> m (Either D.LogoutError ())
deleteSession (D.SessionId sId) =
  withConnection $ do
    res <- del [encodeUtf8 sId]
    case res of
      Left _ ->
        return $ Left D.LogoutErrorCouldNotDeleteSession
      Right _ ->
        return $ Right ()