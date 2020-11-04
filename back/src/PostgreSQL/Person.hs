module PostgreSQL.Person where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import Katip
import PostgreSQL.Common

selectPersons :: PG r m => UserId -> m (Either () [Person])
selectPersons (UserId userId) = do
  result <- withConn $ \connection -> try $ query connection q (userId, userId)
  case result of
    Left (e :: SomeException) -> do
      $(logTM) InfoS $ "Could not execute query: " <> ls (show e)
      return $ Left ()
    Right users ->
      return $ Right users
  where
    q =
      [sql|
        WITH r AS (
          SELECT
            recipient_id,
            request_date,
            is_accepted
          FROM requests
          WHERE sender_id = ?
        )
        SELECT
          users.id,
          users.first_name,
          users.last_name,
          r.request_date
        FROM users
        LEFT OUTER JOIN r
        ON users.id = r.recipient_id
        WHERE users.id != ?
        ORDER BY users.last_name, users.first_name
      |]