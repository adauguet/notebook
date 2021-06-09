module PostgreSQL.Auth where

import ClassyPrelude hiding (Handler, catch, catches, try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import Katip
import PostgreSQL.Common
import Text.StringRandom

insertUser' :: PG r m => D.Email -> D.HashedPassword -> D.Salt -> Text -> Text -> m (Either D.RegistrationError (D.UserId, D.VerificationCode))
insertUser' email password salt firstName lastName = do
  vCode <- liftIO $ stringRandomIO "[A-Za-z0-9]{32}"
  result <- withConn $ \connection -> query connection q (firstName, lastName, email, salt, password, vCode)
  case result of
    [uId] -> return $ Right (uId, vCode)
    list -> return $ Left $ D.RegistrationErrorSqlError $ "Expected returning 1, got " <> tshow (length list) <> " instead."
  where
    q =
      [sql| INSERT INTO users (
              given_name,
              family_name,
              email,
              salt,
              password,
              email_verification_code,
              is_email_verified,
              has_completed_onboarding)
            VALUES (?, ?, ?, ?, ?, ?, false, false)
            RETURNING id
      |]

insertUser :: (PG r m) => D.Email -> D.HashedPassword -> D.Salt -> Text -> Text -> m (Either D.RegistrationError (D.UserId, D.VerificationCode))
insertUser email password salt firstName lastName =
  insertUser' email password salt firstName lastName
    `catches` [ Handler
                  ( \err@SqlError {sqlState = state, sqlErrorMsg = msg} ->
                      if state == "23505" && "users_email_key" `isInfixOf` msg
                        then return $ Left D.RegistrationErrorEmailTaken
                        else return $ Left $ D.RegistrationErrorSqlError $ tshow err
                  ),
                Handler (\(e :: SomeException) -> pure $ Left $ D.RegistrationErrorUnknown $ tshow e)
              ]

updateEmailVerified :: PG r m => D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ())
updateEmailVerified email vCode = do
  let rawEmail = D.rawEmail email
      q_select = [sql|SELECT email_verification_code, is_email_verified FROM users WHERE email = ?|]
  result <- withConn $ \c -> try $ query c q_select (Only rawEmail)
  case result of
    Left (e :: SomeException) -> do
      logLocM WarningS $ "could not execute select: " <> ls (show e)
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
              logLocM WarningS $ "could not execute update: " <> ls (show e)
              return $ Left $ D.EmailVerificationErrorUnknown $ pack $ show e
            Right 1 ->
              return $ Right ()
            Right _ ->
              return $ Left D.EmailVerificationErrorInvalidEmail
    Right _ ->
      return $ Left D.EmailVerificationErrorInvalidEmail

selectCurrentUserFromEmail :: PG r m => D.Email -> m (Maybe D.CurrentUser)
selectCurrentUserFromEmail email = do
  result <- withConn $ \connection -> try $ query connection q (Only email)
  case result of
    Left (e :: SomeException) -> do
      logLocM WarningS $ "Could not execute select: " <> ls (show e)
      return Nothing
    Right [user] ->
      return $ Just user
    _ -> do
      logLocM WarningS $ ls (show result)
      return Nothing
  where q = [sql| SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, avatar_url, email, password, salt, email_verification_code, is_email_verified FROM users WHERE email = ? |]

deleteAuth :: PG r m => D.Email -> D.HashedPassword -> m (Either D.AccountDeletionError ())
deleteAuth email hashedPassword = do
  result <- withConn $ \c -> try $ execute c q (email, hashedPassword)
  case result of
    Left (e :: SomeException) -> do
      logLocM WarningS $ "Could not execute delete: " <> ls (show e)
      return $ Left $ D.AccountDeletionErrorUnknown (tshow e)
    Right 1 ->
      return $ Right ()
    Right _ ->
      return $ Left D.AccountDeletionErrorInvalidAccount
  where
    q = [sql|DELETE FROM users WHERE email = ? AND password = ?|]

updatePassword :: PG r m => D.Email -> D.HashedPassword -> m (Either D.ResetPasswordError ())
updatePassword email hashedPassword = do
  let q = [sql|UPDATE users SET password = ? WHERE email = ?|]
  result <- withConn $ \c -> try $ execute c q (hashedPassword, email)
  case result of
    Left (e :: SomeException) -> do
      logLocM WarningS $ "could not execute update: " <> ls (show e)
      return $ Left D.ResetPasswordErrorUnknwon
    Right 1 ->
      return $ Right ()
    Right _ -> do
      logLocM WarningS "the query returned several results, expected one"
      return $ Left D.ResetPasswordErrorUnknwon
