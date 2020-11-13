module PostgreSQL.Person where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

selectPersons :: PG r m => UserId -> m [Person]
selectPersons (UserId userId) = do
  do withConn $ \connection -> query connection q (Only userId)
  where
    q =
      [sql|
        SELECT
          users.id,
          users.first_name,
          users.last_name,
          sent_requests.id,
          sent_requests.created_at,
          sent_requests.accepted_at,
          received_requests.id,
          received_requests.created_at,
          received_requests.accepted_at,
          received_requests.denied_at
        FROM users
        LEFT JOIN requests sent_requests ON users.id = sent_requests.recipient_id
        LEFT JOIN requests received_requests ON users.id = received_requests.sender_id

        -- hide people denied by the user
        -- do not hide people that have denied the user
        WHERE received_requests.denied_at IS NULL
          AND users.id != ?
        ORDER BY users.last_name, users.first_name
      |]