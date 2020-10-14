{-# LANGUAGE ScopedTypeVariables #-}

module PostgreSQL.Main where

import ClassyPrelude
import Data.Has
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import PostgreSQL.Config

type PG r m = (Has Connection r, MonadIO m, MonadReader r m)

withState :: Config -> (Connection -> IO a) -> IO a
withState config action = do
  conn <- connectPostgreSQL $ connectionString config
  action conn

withConn :: PG r m => (Connection -> IO a) -> m a
withConn action = do
  connection <- asks getter
  liftIO $ action connection

addAuth :: PG r m => D.Auth -> D.VerificationCode -> m (Either D.RegistrationError ())
addAuth (D.Auth email password) vCode = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
  result <- withConn $ \connection -> try $ execute connection q (rawEmail, rawPassword, vCode)
  case result of
    Right _ -> return $ Right ()
    Left err@SqlError {sqlState = state, sqlErrorMsg = msg} ->
      if state == "23505" && "users_email_key" `isInfixOf` msg
        then return $ Left D.RegistrationErrorEmailTaken
        else return $ Left $ D.RegistrationErrorUnknown $ pack $ show err
  where
    q = "INSERT INTO users (email, password, email_verification_code, is_email_verified) VALUES (?, ?, ?, false)"

setEmailVerified :: PG r m => D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ())
setEmailVerified email vCode = do
  let rawEmail = D.rawEmail email
  let q_select = "SELECT email_verification_code, is_email_verified FROM users WHERE email = ?"
  result <- withConn $ \c -> try $ query c q_select (Only rawEmail)
  case result of
    Right [(_, True)] ->
      return $ Left D.EmailVerificationErrorEmailAlreadyVerified
    Right [(code, False)] ->
      if code /= vCode
        then return $ Left D.EmailVerificationErrorInvalidCode
        else do
          let q = "UPDATE users SET is_email_verified = 'true' WHERE email = ? AND email_verification_code = ?"
          res2 <- withConn $ \connection -> try $ execute connection q (rawEmail, vCode)
          case res2 of
            Left err@SqlError {} ->
              return $ Left $ D.EmailVerificationErrorUnknown $ pack $ show err
            Right 1 ->
              return $ Right ()
            Right _ ->
              return $ Left D.EmailVerificationErrorInvalidEmail
    Right _ ->
      return $ Left $ D.EmailVerificationErrorInvalidEmail
    Left err@SqlError {} ->
      return $ Left $ D.EmailVerificationErrorUnknown $ pack (show err)