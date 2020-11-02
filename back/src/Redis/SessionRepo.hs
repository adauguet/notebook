module Redis.SessionRepo where

import ClassyPrelude
import Database.Redis
import qualified Domain.Types as D
import Domain.User
import Redis.Common
import Text.StringRandom

-- SessionRepo

newSession :: RE r m => D.UserId -> User -> m (Maybe D.SessionId)
newSession userId user = do
  sId <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res1 <- sadd (sessionIDsKey userId) [encodeUtf8 sId]
    res2 <-
      hmset
        (userKey userId)
        [ ("first_name", encodeUtf8 $ userFirstName user),
          ("last_name", encodeUtf8 $ userLastName user)
        ]
    case (res1, res2) of
      (Right 1, Right Ok) ->
        return $ Just $ D.SessionId sId
      _ ->
        return Nothing

isSessionValid :: RE r m => D.UserId -> D.SessionId -> m (Maybe User)
isSessionValid userId (D.SessionId sId) =
  withConnection $ do
    res1 <- sismember (sessionIDsKey userId) (encodeUtf8 sId)
    res2 <- hmget (userKey userId) ["first_name", "last_name"]
    case (res1, res2) of
      (Right True, Right [Just firstName, Just lastName]) ->
        return $ Just $ User (decodeUtf8 firstName) (decodeUtf8 lastName)
      _ ->
        return Nothing

deleteSession :: RE r m => D.UserId -> m (Either D.LogoutError ())
deleteSession userId =
  withConnection $ do
    res <- del [sessionIDsKey userId, userKey userId]
    case res of
      Left _ ->
        return $ Left D.LogoutErrorUnknown
      Right _ ->
        return $ Right ()

userKey :: D.UserId -> ByteString
userKey (D.UserId userId) =
  "user:" ++ (encodeUtf8 $ tshow userId)

sessionIDsKey :: D.UserId -> ByteString
sessionIDsKey (D.UserId userId) =
  "user:" ++ (encodeUtf8 $ tshow userId) ++ ":session_ids"