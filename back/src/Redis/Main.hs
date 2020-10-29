module Redis.Main where

import ClassyPrelude
import Data.Has
import Database.Redis
import qualified Domain.Types as D
import Text.StringRandom

type State = Connection

type RE r m = (Has State r, MonadIO m, MonadReader r m)

withState :: (State -> IO a) -> IO a
withState action = do
  connection <- checkedConnect defaultConnectInfo
  action connection

withConnection :: RE r m => Redis b -> m b
withConnection action = do
  connection <- asks getter
  liftIO $ runRedis connection action

-- SessionRepo

newSession :: RE r m => D.Email -> m (Maybe D.SessionId)
newSession email = do
  sId <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res <- sadd (sessionIDsKey email) [encodeUtf8 sId]
    case res of
      Left _ ->
        return Nothing
      Right 1 ->
        return $ Just $ D.SessionId sId
      Right _ ->
        return Nothing

isSessionValid :: RE r m => D.Email -> D.SessionId -> m (Maybe Bool)
isSessionValid email (D.SessionId sId) =
  withConnection $ do
    res <- sismember (sessionIDsKey email) (encodeUtf8 sId)
    case res of
      Left _ ->
        return Nothing
      Right b ->
        return $ Just b

deleteSession :: RE r m => D.Email -> m (Either D.LogoutError ())
deleteSession email =
  withConnection $ do
    res <- del [sessionIDsKey email]
    case res of
      Left _ ->
        return $ Left D.LogoutErrorUnknown
      Right _ ->
        return $ Right ()

sessionIDsKey :: D.Email -> ByteString
sessionIDsKey email =
  "user:" ++ (encodeUtf8 $ D.rawEmail email) ++ ":session_ids"

-- ResetTokenRepo

newResetToken :: RE r m => D.Email -> m (Either D.ForgotPasswordError D.ResetToken)
newResetToken email = do
  token <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  withConnection $ do
    res <-
      setOpts
        (resetTokenKey email)
        (encodeUtf8 token)
        SetOpts
          { setSeconds = Just 3600,
            setMilliseconds = Nothing,
            setCondition = Nothing
          }
    case res of
      Left _ ->
        return $ Left D.ForgotPasswordErrorCouldNotCreateResetToken
      Right _ ->
        return $ Right token

checkResetToken :: RE r m => D.Email -> D.ResetToken -> m Bool
checkResetToken email token =
  withConnection $ do
    res <- get $ resetTokenKey email
    case res of
      Right (Just token') ->
        return (token == decodeUtf8 token')
      _ ->
        return False

deleteResetToken :: RE r m => D.Email -> m (Either D.ResetPasswordError ())
deleteResetToken email =
  withConnection $ do
    res <- del [resetTokenKey email]
    case res of
      Left _ ->
        return $ Left D.ResetPasswordErrorUnknwon
      Right _ ->
        return $ Right ()

resetTokenKey :: D.Email -> ByteString
resetTokenKey email =
  "user:" ++ (encodeUtf8 $ D.rawEmail email) ++ ":reset-token"
