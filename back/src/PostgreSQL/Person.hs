module PostgreSQL.Person where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import Katip
import PostgreSQL.Common

selectPersons :: PG r m => UserId -> m (Either () [Person])
selectPersons (UserId _) = do
  result <- withConn $ \connection -> try $ query_ connection q
  case result of
    Left (e :: SomeException) -> do
      $(logTM) InfoS $ "Could not execute query: " <> ls (show e)
      return $ Left ()
    Right users ->
      return $ Right users
  where
    q =
      [sql|
        SELECT
          id,
          first_name,
          last_name
        FROM users
        ORDER BY last_name, first_name
      |]