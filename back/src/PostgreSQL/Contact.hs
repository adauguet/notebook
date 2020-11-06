module PostgreSQL.Contact where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

getContacts :: PG r m => D.UserId -> m [D.Contact]
getContacts (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              first_name,
              last_name,
              email
            FROM requests, users
            WHERE (recipient_id = ? OR sender_id = ?)
              AND accepted_at IS NOT NULL
              AND sender_id = users.id
            ORDER BY last_name, first_name
      |]
      (userId, userId)
  return res