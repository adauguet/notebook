module PostgreSQL.Request where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Either D.RequestError ())
insertRequest uId receipientId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| INSERT INTO requests (sender_id, recipient_id, created_at)
            VALUES (?, ?, ?)
      |]
      (uId, receipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.RequestError

getPendingSentRequests :: PG r m => D.CurrentUserId -> m [D.SentRequest]
getPendingSentRequests uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                requests.id,
                first_name,
                last_name,
                created_at
              FROM requests, users
              WHERE sender_id = ?
                AND accepted_at IS NULL
                AND recipient_id = users.id
      |]
        (Only uId)

getPendingReceivedRequests :: PG r m => D.CurrentUserId -> m [D.ReceivedRequest]
getPendingReceivedRequests uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                requests.id,
                first_name,
                last_name,
                created_at,
                denied_at
              FROM requests, users
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
                AND sender_id = users.id
      |]
        (Only uId)

updateRequestAccepted :: PG r m => D.CurrentUserId -> D.RequestId -> m (Either Text ())
updateRequestAccepted uId requestId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET accepted_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND denied_at IS NULL
      |]
      (now, requestId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateRequestDenied :: PG r m => D.CurrentUserId -> D.RequestId -> m (Either Text ())
updateRequestDenied uId requestId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET denied_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND accepted_at IS NULL
      |]
      (now, requestId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

selectSentRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Maybe D.SentRequest)
selectSentRequest currentUserId userId = do
  res <- withConn $ \connection -> query connection q (currentUserId, userId)
  case res of
    [req] ->
      return $ Just req
    _ ->
      return Nothing
  where
    q =
      [sql|
          SELECT
              requests.id,
              users.first_name,
              users.last_name,
              requests.created_at
            FROM requests
            INNER JOIN users ON users.id = requests.recipient_id
            WHERE sender_id = ?
              AND accepted_at IS NULL
              AND recipient_id = ?
          |]

selectReceivedRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Maybe D.ReceivedRequest)
selectReceivedRequest currentUserId userId = do
  res <- withConn $ \connection -> query connection q (currentUserId, userId)
  case res of
    [req] ->
      return $ Just req
    _ ->
      return Nothing
  where
    q =
      [sql|
          SELECT
            requests.id,
            users.first_name,
            users.last_name,
            requests.created_at,
            requests.denied_at
          FROM requests
          INNER JOIN users ON users.id = requests.sender_id
          WHERE recipient_id = ?
            AND accepted_at IS NULL
            AND sender_id = ?
          |]