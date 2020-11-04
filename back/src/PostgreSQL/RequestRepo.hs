module PostgreSQL.RequestRepo where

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
      [sql| INSERT INTO requests
              (sender_id, recipient_id, request_date, is_accepted)
            VALUES (?, ?, ?, false)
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
              users.first_name,
              users.last_name,
              requests.request_date,
              requests.status
            FROM requests, users
            WHERE requests.sender_id = ?
              AND requests.status = 'pending'
              AND requests.recipient_id = users.id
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
              users.first_name,
              users.last_name,
              requests.request_date,
              requests.status
            FROM requests, users
            WHERE requests.recipient_id = ?
              AND requests.status = 'pending'
              AND requests.sender_id = users.id
      |]
      (Only userId)
  return res

updateRequestAccepted :: PG r m => D.UserId -> D.RequestId -> m (Either Text ())
updateRequestAccepted (D.UserId userId) (D.RequestId requestId) = do
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET status = 'accepted'
            WHERE id = ?
              AND recipient_id = ?
      |]
      (requestId, userId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateRequestDenied :: PG r m => D.UserId -> D.RequestId -> m (Either Text ())
updateRequestDenied (D.UserId userId) (D.RequestId requestId) = do
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET status = 'denied'
            WHERE id = ?
              AND recipient_id = ?
      |]
      (requestId, userId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

getAcceptedRequests :: PG r m => D.UserId -> m [D.Request]
getAcceptedRequests (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              requests.id,
              users.first_name,
              users.last_name,
              requests.request_date,
              requests.status
            FROM requests, users
            WHERE (requests.recipient_id = ? OR requests.sender_id = ?)
              AND requests.status = 'accepted'
              AND requests.sender_id = users.id
      |]
      (userId, userId)
  return res
