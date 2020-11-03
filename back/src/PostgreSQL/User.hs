module PostgreSQL.User where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import Katip
import PostgreSQL.Common

selectUser :: PG r m => UserId -> m (Either () User)
selectUser (UserId userId) = do
  result <- withConn $ \connection ->
    try $ query connection q (Only userId)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) InfoS $ "Could not execute query: " <> ls (show e)
      return $ Left ()
    Right [user] ->
      return $ Right user
    Right _ -> do
      $(logTM) WarningS "Expected one result at most."
      return $ Left ()
  where
    q = [sql|SELECT first_name, last_name FROM users WHERE auth_id = ?|]

selectUsers :: PG r m => UserId -> m (Either () [User])
selectUsers (UserId userId) = do
  result <- withConn $ \connection -> try $ query connection q (Only userId)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) InfoS $ "Could not execute query: " <> ls (show e)
      return $ Left ()
    Right users ->
      return $ Right users
  where
    -- q = [sql|SELECT first_name, last_name FROM users WHERE first_name = '?%' OR last_name = '?%'|]
    q = [sql|SELECT first_name, last_name FROM users WHERE id != ?|]