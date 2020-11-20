module Redis.SessionRepo where

import ClassyPrelude
import Database.Redis
import qualified Domain.Types as D
import Redis.Common
import Text.StringRandom

-- SessionRepo

newSession :: RE r m => D.CurrentUserId -> D.CurrentUser -> m (Maybe D.SessionId)
newSession uId user = do
  sId <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res1 <- sadd (sessionIDsKey uId) [encodeUtf8 sId]
    res2 <-
      hmset
        (userKey uId)
        [ ("first_name", encodeUtf8 $ D.currentUserFirstName user),
          ("last_name", encodeUtf8 $ D.currentUserLastName user)
        ]
    case (res1, res2) of
      (Right 1, Right Ok) ->
        return $ Just $ D.SessionId sId
      _ ->
        return Nothing

isSessionValid :: RE r m => D.CurrentUserId -> D.SessionId -> m (Maybe D.CurrentUser)
isSessionValid uId (D.SessionId sId) =
  withConnection $ do
    res1 <- sismember (sessionIDsKey uId) (encodeUtf8 sId)
    res2 <- hmget (userKey uId) ["first_name", "last_name"]
    case (res1, res2) of
      (Right True, Right [Just firstName, Just lastName]) ->
        return $ Just $ D.CurrentUser (decodeUtf8 firstName) (decodeUtf8 lastName)
      _ ->
        return Nothing

deleteSession :: RE r m => D.CurrentUserId -> m (Either D.LogoutError ())
deleteSession uId =
  withConnection $ do
    res <- del [sessionIDsKey uId, userKey uId]
    case res of
      Left _ ->
        return $ Left D.LogoutErrorUnknown
      Right _ ->
        return $ Right ()

userKey :: D.CurrentUserId -> ByteString
userKey (D.CurrentUserId uId) =
  "user:" ++ encodeUtf8 (tshow uId)

sessionIDsKey :: D.CurrentUserId -> ByteString
sessionIDsKey (D.CurrentUserId uId) =
  "user:" ++ encodeUtf8 (tshow uId) ++ ":session_ids"