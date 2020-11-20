module PostgreSQL.Auth where

import ClassyPrelude hiding (Handler, catch, catches, try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import Katip
import PostgreSQL.Common
import Text.StringRandom

insertUser' :: PG r m => D.Auth -> D.CurrentUser -> m (Either D.RegistrationError D.VerificationCode)
insertUser' (D.Auth email password) user = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      firstName = D.currentUserFirstName user
      lastName = D.currentUserLastName user
  vCode <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  result <- withConn $ \connection -> execute connection insertUserQ (rawEmail, vCode, rawPassword, firstName, lastName)
  case result of
    1 -> return $ Right vCode
    x -> return $ Left $ D.RegistrationErrorSqlError $ "Expected returning 1, got " <> tshow x <> " instead."
  where
    insertUserQ =
      [sql| INSERT INTO users (email, email_verification_code, is_email_verified, password, first_name, last_name)
            VALUES (?, ?, false, ?, ?, ?)
      |]

insertUser :: (PG r m) => D.Auth -> D.CurrentUser -> m (Either D.RegistrationError D.VerificationCode)
insertUser auth user =
  insertUser' auth user
    `catches` [ Handler
                  ( \err@SqlError {sqlState = state, sqlErrorMsg = msg} ->
                      if state == "23505" && "users_email_key" `isInfixOf` msg
                        then return $ Left D.RegistrationErrorEmailTaken
                        else return $ Left $ D.RegistrationErrorSqlError $ tshow err
                  ),
                Handler (\(e :: SomeException) -> return $ Left $ D.RegistrationErrorUnknown $ tshow e)
              ]

setEmailVerified :: PG r m => D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ())
setEmailVerified email vCode = do
  let rawEmail = D.rawEmail email
      q_select = [sql|SELECT email_verification_code, is_email_verified FROM users WHERE email = ?|]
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
          let q = [sql|UPDATE users SET is_email_verified = 'true' WHERE email = ? AND email_verification_code = ?|]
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
      return $ Left D.EmailVerificationErrorInvalidEmail

getUserByAuth :: PG r m => D.Auth -> m (Maybe (D.CurrentUserId, D.CurrentUser, Bool))
getUserByAuth (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      q = [sql|SELECT id, first_name, last_name, is_email_verified FROM users WHERE email = ? AND password = ?|]
  result <- withConn $ \c -> try $ query c q (rawEmail, rawPassword)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "Could not execute select: " <> ls (show e)
      return Nothing
    Right [(uId, firstName, lastName, isEmailVerified)] ->
      return $ Just (uId, D.CurrentUser firstName lastName, isEmailVerified)
    _ -> do
      $(logTM) WarningS $ ls (show result)
      return Nothing

deleteAuth :: PG r m => D.Auth -> m (Either D.AccountDeletionError ())
deleteAuth (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
      q = [sql|DELETE FROM users WHERE email = ? AND password = ?|]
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
      q = [sql|UPDATE users SET password = ? WHERE email = ?|]
  result <- withConn $ \c -> try $ execute c q (rawPassword, rawEmail)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) WarningS $ "could not execute update: " <> ls (show e)
      return $ Left D.ResetPasswordErrorUnknwon
    Right 1 ->
      return $ Right ()
    Right _ ->
      return $ Left D.ResetPasswordErrorUnknwon
