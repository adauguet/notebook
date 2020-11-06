module PostgreSQL.Request where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertRequest :: PG r m => D.UserId -> D.UserId -> m (Either D.RequestError ())
insertRequest (D.UserId userId) (D.UserId receipientId) = do
  now <- liftIO $ getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| INSERT INTO requests (sender_id, recipient_id, request_date)
            VALUES (?, ?, ?)
      |]
      (userId, receipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.RequestError

getPendingSentRequests :: PG r m => D.UserId -> m [D.Request]
getPendingSentRequests (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              requests.id,
              first_name,
              last_name,
              created_at,
              accepted_at,
              denied_at
            FROM requests, users
            WHERE sender_id = ?
              AND accepted_at IS NULL
              AND denied_at IS NULL
              AND recipient_id = users.id
      |]
      (Only userId)
  return res

getPendingReceivedRequests :: PG r m => D.UserId -> m [D.Request]
getPendingReceivedRequests (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              requests.id,
              first_name,
              last_name,
              created_at,
              accepted_at,
              denied_at
            FROM requests, users
            WHERE recipient_id = ?
              AND accepted_at IS NULL
              AND denied_at IS NULL
              AND sender_id = users.id
      |]
      (Only userId)
  return res

updateRequestAccepted :: PG r m => D.UserId -> D.RequestId -> m (Either Text ())
updateRequestAccepted (D.UserId userId) (D.RequestId requestId) = do
  now <- liftIO $ getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET accepted_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND denied_at IS NULL
      |]
      (now, requestId, userId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateRequestDenied :: PG r m => D.UserId -> D.RequestId -> m (Either Text ())
updateRequestDenied (D.UserId userId) (D.RequestId requestId) = do
  now <- liftIO $ getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET denied_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND accepted_at IS NULL
      |]
      (now, requestId, userId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)
