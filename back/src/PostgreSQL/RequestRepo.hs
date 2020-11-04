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
      [sql| INSERT INTO requests (sender_id, recipient_id, request_date, is_accepted)
            VALUES (?, ?, ?, false)
      |]
      (userId, receipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.RequestError

getAllRequestsBy :: PG r m => D.UserId -> m [D.Request]
getAllRequestsBy (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              requests.id,
              users.first_name,
              users.last_name,
              requests.request_date
            FROM requests, users
            WHERE requests.sender_id = ?
              AND is_accepted = false
              AND requests.recipient_id = users.id
      |]
      (Only userId)
  return res

getAllRequestsReceived :: PG r m => D.UserId -> m [D.Request]
getAllRequestsReceived (D.UserId userId) = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT id, sender_id, recipient_id, request_date, is_accepted
            FROM requests
            WHERE recipient_id = ? AND is_accepted = false
      |]
      (Only userId)
  return res
