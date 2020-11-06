module PostgreSQL.Person where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import Katip
import PostgreSQL.Common

selectPersons :: PG r m => UserId -> m (Either () [Person])
selectPersons (UserId userId) = do
  result <- withConn $ \connection -> try $ query connection q (Only userId)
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
          persons.id,
          persons.first_name,
          persons.last_name,
          requests_sent.created_at AS request_sent_at,
          requests_received.created_at AS request_received_at,

          -- keep only one accepted_at
          CASE
            WHEN requests_sent.accepted_at IS NOT NULL
            THEN requests_sent.accepted_at
            ELSE requests_received.accepted_at
          END request_accepted_at
        FROM users persons
        LEFT JOIN requests requests_sent ON persons.id = requests_sent.recipient_id
        LEFT JOIN requests requests_received ON persons.id = requests_received.sender_id

        -- hide people denied by the user
        -- do not hide people that have denied the user
        WHERE requests_received.denied_at IS NULL
          AND persons.id != ?
        ORDER BY persons.last_name, persons.first_name
      |]