module Redis.ResetTokenRepo where

import ClassyPrelude
import Database.Redis
import qualified Domain.Types as D
import Redis.Common
import Text.StringRandom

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
      Left _ -> do
        return $ Left D.ResetPasswordErrorCouldNotDeleteResetToken
      Right _ ->
        return $ Right ()

resetTokenKey :: D.Email -> ByteString
resetTokenKey email =
  "user:" ++ encodeUtf8 (D.rawEmail email) ++ ":reset-token"
