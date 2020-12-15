module Redis.SessionRepo where

import ClassyPrelude
import Database.Redis
import qualified Domain.Types as D
import Redis.Common
import Text.StringRandom

-- SessionRepo

newSession :: RE r m => D.CurrentUser -> m (Maybe D.SessionId)
newSession (D.CurrentUser uId firstName lastName (D.Email email) _ _ _ _) = do
  sId <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res1 <- sadd (sessionIDsKey uId) [encodeUtf8 sId]
    res2 <-
      hmset
        (userKey uId)
        [ ("first_name", encodeUtf8 firstName),
          ("last_name", encodeUtf8 lastName),
          ("email", encodeUtf8 email)
        ]
    case (res1, res2) of
      (Right 1, Right Ok) ->
        return $ Just $ D.SessionId sId
      _ ->
        return Nothing

isSessionValid :: RE r m => D.UserId -> D.SessionId -> m (Maybe D.User)
isSessionValid uId (D.SessionId sId) =
  withConnection $ do
    res1 <- sismember (sessionIDsKey uId) (encodeUtf8 sId)
    res2 <- hmget (userKey uId) ["first_name", "last_name", "email"]
    case (res1, res2) of
      (Right True, Right [Just firstName, Just lastName, Just email]) ->
        return $
          Just $ D.User uId (decodeUtf8 firstName) (decodeUtf8 lastName) (D.Email $ decodeUtf8 email)
      _ ->
        return Nothing

deleteSession :: RE r m => D.UserId -> m (Either D.LogoutError ())
deleteSession uId =
  withConnection $ do
    res <- del [sessionIDsKey uId, userKey uId]
    case res of
      Left _ ->
        return $ Left D.LogoutErrorUnknown
      Right _ ->
        return $ Right ()

userKey :: D.UserId -> ByteString
userKey (D.UserId uId) =
  "user:" ++ encodeUtf8 (tshow uId)

sessionIDsKey :: D.UserId -> ByteString
sessionIDsKey (D.UserId uId) =
  "user:" ++ encodeUtf8 (tshow uId) ++ ":session_ids"