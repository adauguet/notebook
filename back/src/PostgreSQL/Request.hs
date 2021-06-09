module PostgreSQL.Request where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Either D.CreateRequestError ())
insertRequest uId recipientId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| INSERT INTO requests (sender_id, recipient_id, created_at)
            VALUES (?, ?, ?)
            ON CONFLICT DO NOTHING
      |]
      (uId, recipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.CreateRequestError

selectPendingSentRequests :: PG r m => D.CurrentUserId -> m [D.RequestedUser]
selectPendingSentRequests uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                users.id,
                users.prefix,
                users.given_name,
                users.middle_name,
                users.family_name,
                users.previous_family_name,
                users.suffix,
                users.avatar_url,
                requests.created_at
              FROM requests, users
              WHERE sender_id = ?
                AND accepted_at IS NULL
                AND recipient_id = users.id
      |]
        (Only uId)

selectPendingReceivedRequests :: PG r m => D.CurrentUserId -> m [D.RequestingUser]
selectPendingReceivedRequests uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                users.id,
                users.prefix,
                users.given_name,
                users.middle_name,
                users.family_name,
                users.previous_family_name,
                users.suffix,
                users.avatar_url,
                requests.created_at,
                requests.denied_at
              FROM requests, users
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
                AND sender_id = users.id
      |]
        (Only uId)

updateRequestAccepted :: PG r m => D.CurrentUserId -> D.UserId -> m (Either Text ())
updateRequestAccepted uId senderId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET accepted_at = ?
            WHERE sender_id = ?
              AND recipient_id = ?
              AND denied_at IS NULL
      |]
      (now, senderId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateRequestIgnored :: PG r m => D.CurrentUserId -> D.UserId -> m (Either Text ())
updateRequestIgnored uId senderId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE requests
            SET denied_at = ?
            WHERE sender_id = ?
              AND recipient_id = ?
              AND accepted_at IS NULL
      |]
      (now, senderId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ tshow x

deleteRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Either Text ())
deleteRequest senderId recipientId = do
  res <- withConn $ \c -> execute c q (senderId, recipientId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 deleted row, got " ++ tshow x
  where
    q = [sql|DELETE FROM requests WHERE sender_id = ? AND recipient_id = ?|]

selectSentRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Maybe D.RequestedUser)
selectSentRequest uId recipientId = do
  res <- withConn $ \connection -> query connection q (uId, recipientId)
  case res of
    [req] ->
      return $ Just req
    _ ->
      return Nothing
  where
    q =
      [sql|
          SELECT
              users.id,
              users.prefix,
              users.given_name,
              users.middle_name,
              users.family_name,
              users.previous_family_name,
              users.suffix,
              users.avatar_url,
              requests.created_at
            FROM requests
            INNER JOIN users ON users.id = requests.recipient_id
            WHERE sender_id = ?
              AND accepted_at IS NULL
              AND recipient_id = ?
          |]

selectReceivedRequest :: PG r m => D.CurrentUserId -> D.UserId -> m (Maybe D.RequestingUser)
selectReceivedRequest uId senderId = do
  res <- withConn $ \connection -> query connection q (uId, senderId)
  case res of
    [req] ->
      return $ Just req
    _ ->
      return Nothing
  where
    q =
      [sql|
          SELECT
            users.id,
            users.prefix,
            users.given_name,
            users.middle_name,
            users.family_name,
            users.previous_family_name,
            users.suffix,
            users.avatar_url,
            requests.created_at,
            requests.denied_at
          FROM requests
          INNER JOIN users ON users.id = requests.sender_id
          WHERE recipient_id = ?
            AND accepted_at IS NULL
            AND sender_id = ?
          |]

selectSentRequestsCount :: PG r m => D.CurrentUserId -> m (Either Text Int)
selectSentRequestsCount uId = do
  res <- withConn $ \c -> try $ query c q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get sent requests count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "could not get sent requests count: expected an int"
  where
    q =
      [sql| SELECT COUNT(*)
              FROM requests
              WHERE sender_id = ?
                AND accepted_at IS NULL
      |]

selectReceivedRequestsCount :: PG r m => D.CurrentUserId -> m (Either Text Int)
selectReceivedRequestsCount uId = do
  res <- withConn $ \c -> try $ query c q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get received requests count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "could not get received requests count: expected an int"
  where
    q =
      [sql| SELECT COUNT(*)
              FROM requests
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
      |]