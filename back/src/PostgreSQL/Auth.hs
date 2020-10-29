{-# LANGUAGE ScopedTypeVariables #-}

module PostgreSQL.Auth where

import ClassyPrelude
import Data.Has
import Database.PostgreSQL.Simple
import qualified Domain.Types as D
import Katip
import PostgreSQL.Config
import Text.StringRandom

type State = Connection

type PG r m = (Has State r, MonadIO m, MonadReader r m, KatipContext m)

withState :: Config -> (State -> IO a) -> IO a
withState config action = do
  conn <- connectPostgreSQL $ connectionString config
  action conn

withConn :: PG r m => (Connection -> IO a) -> m a
withConn action = do
  connection <- asks getter
  liftIO $ action connection

addAuth :: PG r m => D.Auth -> m (Either D.RegistrationError D.VerificationCode)
addAuth (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
  vCode <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  result <- withConn $ \connection -> try $ execute connection q (rawEmail, rawPassword, vCode)
  case result of
    Right _ ->
      return $ Right vCode
    Left err@SqlError {sqlState = state, sqlErrorMsg = msg} ->
      if state == "23505" && "auths_email_key" `isInfixOf` msg
        then return $ Left D.RegistrationErrorEmailTaken
        else return $ Left $ D.RegistrationErrorUnknown $ pack $ show err
  where
    q = "INSERT INTO auths (email, password, email_verification_code, is_email_verified) VALUES (?, ?, ?, false)"

setEmailVerified :: PG r m => D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ())
setEmailVerified email vCode = do
  let rawEmail = D.rawEmail email
      q_select = "SELECT email_verification_code, is_email_verified FROM auths WHERE email = ?"
  result <- withConn $ \c -> try $ query c q_select (Only rawEmail)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "could not execute select: " <> ls (show e)
      return $ Left $ D.EmailVerificationErrorUnknown $ pack (show e)
    Right [(_, True)] ->
      return $ Left D.EmailVerificationErrorEmailAlreadyVerified
    Right [(code, False)] ->
      if code /= vCode
        then return $ Left D.EmailVerificationErrorInvalidCode
        else do
          let q = "UPDATE auths SET is_email_verified = 'true' WHERE email = ? AND email_verification_code = ?"
          res2 <- withConn $ \connection -> try $ execute connection q (rawEmail, vCode)
          case res2 of
            Left (e :: SomeException) -> do
              $(logTM) WarningS $ "could not execute update: " <> ls (show e)
              return $ Left $ D.EmailVerificationErrorUnknown $ pack $ show e
            Right 1 ->
              return $ Right ()
            Right _ ->
              return $ Left D.EmailVerificationErrorInvalidEmail
    Right _ ->
      return $ Left $ D.EmailVerificationErrorInvalidEmail

findUserByAuth :: PG r m => D.Auth -> m (Maybe (D.UserId, Bool))
findUserByAuth (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      q = "SELECT id, is_email_verified FROM auths WHERE email = ? AND password = ?"
  result <- withConn $ \c -> try $ query c q (rawEmail, rawPassword)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "Could not execute select: " <> ls (show e)
      return Nothing
    Right [(uId, isEmailVerified)] ->
      return $ Just (D.UserId uId, isEmailVerified)
    _ -> do
      $(logTM) WarningS $ ls (show result)
      return Nothing

deleteAuth :: PG r m => D.Auth -> m (Either D.AccountDeletionError ())
deleteAuth (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      q = "DELETE FROM auths WHERE email = ? AND password = ?"
  result <- withConn $ \c -> try $ execute c q (rawEmail, rawPassword)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "Could not execute delete: " <> ls (show e)
      return $ Left D.AccountDeletionErrorUnknown
    Right 1 ->
      return $ Right ()
    Right _ ->
      return $ Left D.AccountDeletionErrorInvalidAccount

updatePassword :: PG r m => D.Email -> D.Password -> m (Either D.ResetPasswordError ())
updatePassword email password = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      q = "UPDATE auths SET password = ? WHERE email = ?"
  result <- withConn $ \c -> try $ execute c q (rawPassword, rawEmail)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "could not execute update: " <> ls (show e)
      return $ Left D.ResetPasswordErrorUnknwon
    Right 1 ->
      return $ Right ()
    Right _ ->
      return $ Left D.ResetPasswordErrorUnknwon