module PostgreSQL.Invite where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertInvite :: PG r m => D.UserId -> D.UserId -> m (Either D.CreateInviteError ())
insertInvite uId recipientId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| INSERT INTO invites (sender_id, recipient_id, created_at)
            VALUES (?, ?, ?)
      |]
      (uId, recipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.CreateInviteError

getPendingSentInvites :: PG r m => D.UserId -> m [D.InvitedUser]
getPendingSentInvites uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                users.id,
                users.first_name,
                users.last_name,
                invites.created_at
              FROM invites, users
              WHERE sender_id = ?
                AND accepted_at IS NULL
                AND recipient_id = users.id
      |]
        (Only uId)

getPendingReceivedInvites :: PG r m => D.UserId -> m [D.InvitingUser]
getPendingReceivedInvites uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                users.id,
                users.first_name,
                users.last_name,
                invites.created_at,
                invites.denied_at
              FROM invites, users
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
                AND sender_id = users.id
      |]
        (Only uId)

updateInviteAccepted :: PG r m => D.UserId -> D.UserId -> m (Either Text ())
updateInviteAccepted uId senderId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE invites
            SET accepted_at = ?
            WHERE sender_id = ?
              AND recipient_id = ?
              AND denied_at IS NULL
      |]
      (now, senderId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateInviteIgnored :: PG r m => D.UserId -> D.UserId -> m (Either Text ())
updateInviteIgnored uId senderId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE invites
            SET denied_at = ?
            WHERE sender_id = ?
              AND recipient_id = ?
              AND accepted_at IS NULL
      |]
      (now, senderId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ tshow x

deleteInvite :: PG r m => D.UserId -> D.UserId -> m (Either Text ())
deleteInvite senderId recipientId = do
  res <- withConn $ \c -> execute c q (senderId, recipientId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 deleted row, got " ++ tshow x
  where
    q = [sql|DELETE FROM invites WHERE sender_id = ? AND recipient_id = ?|]

selectSentInvite :: PG r m => D.UserId -> D.UserId -> m (Maybe D.InvitedUser)
selectSentInvite uId recipientId = do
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
              users.first_name,
              users.last_name,
              invites.created_at
            FROM invites
            INNER JOIN users ON users.id = invites.recipient_id
            WHERE sender_id = ?
              AND accepted_at IS NULL
              AND recipient_id = ?
          |]

selectReceivedInvite :: PG r m => D.UserId -> D.UserId -> m (Maybe D.InvitingUser)
selectReceivedInvite uId senderId = do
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
            users.first_name,
            users.last_name,
            invites.created_at,
            invites.denied_at
          FROM invites
          INNER JOIN users ON users.id = invites.sender_id
          WHERE recipient_id = ?
            AND accepted_at IS NULL
            AND sender_id = ?
          |]

getSentInvitesCount :: PG r m => D.UserId -> m (Either Text Int)
getSentInvitesCount uId = do
  res <- withConn $ \c -> try $ query c q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get sent invites count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "could not get sent invites count: expected an int"
  where
    q =
      [sql| SELECT COUNT(*)
              FROM invites
              WHERE sender_id = ?
                AND accepted_at IS NULL
      |]

getReceivedInvitesCount :: PG r m => D.UserId -> m (Either Text Int)
getReceivedInvitesCount uId = do
  res <- withConn $ \c -> try $ query c q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get received invites count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "could not get received invites count: expected an int"
  where
    q =
      [sql| SELECT COUNT(*)
              FROM invites
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
      |]