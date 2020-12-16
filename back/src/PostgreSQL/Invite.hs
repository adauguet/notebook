module PostgreSQL.Invite where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertInvite :: PG r m => D.UserId -> D.UserId -> m (Either D.CreateInviteError ())
insertInvite uId receipientId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| INSERT INTO invites (sender_id, recipient_id, created_at)
            VALUES (?, ?, ?)
      |]
      (uId, receipientId, now)
  case res of
    1 ->
      return $ Right ()
    _ ->
      return $ Left D.CreateInviteError

getPendingSentInvites :: PG r m => D.UserId -> m [D.SentInvite]
getPendingSentInvites uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                invites.id,
                first_name,
                last_name,
                invites.created_at
              FROM invites, users
              WHERE sender_id = ?
                AND accepted_at IS NULL
                AND recipient_id = users.id
      |]
        (Only uId)

getPendingReceivedInvites :: PG r m => D.UserId -> m [D.ReceivedInvite]
getPendingReceivedInvites uId = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT
                invites.id,
                first_name,
                last_name,
                invites.created_at,
                denied_at
              FROM invites, users
              WHERE recipient_id = ?
                AND accepted_at IS NULL
                AND denied_at IS NULL
                AND sender_id = users.id
      |]
        (Only uId)

updateInviteAccepted :: PG r m => D.UserId -> D.InviteId -> m (Either Text ())
updateInviteAccepted uId inviteId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE invites
            SET accepted_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND denied_at IS NULL
      |]
      (now, inviteId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

updateInviteIgnored :: PG r m => D.UserId -> D.InviteId -> m (Either Text ())
updateInviteIgnored uId inviteId = do
  now <- liftIO getCurrentTime
  res <- withConn $ \connection ->
    execute
      connection
      [sql| UPDATE invites
            SET denied_at = ?
            WHERE id = ?
              AND recipient_id = ?
              AND accepted_at IS NULL
      |]
      (now, inviteId, uId)
  case res of
    1 -> return $ Right ()
    x -> return $ Left $ "Expected 1 updated row, got " ++ fromString (show x)

selectSentInvite :: PG r m => D.UserId -> D.UserId -> m (Maybe D.SentInvite)
selectSentInvite currentUserId userId = do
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
              invites.id,
              users.first_name,
              users.last_name,
              invites.created_at
            FROM invites
            INNER JOIN users ON users.id = invites.recipient_id
            WHERE sender_id = ?
              AND accepted_at IS NULL
              AND recipient_id = ?
          |]

selectReceivedInvite :: PG r m => D.UserId -> D.UserId -> m (Maybe D.ReceivedInvite)
selectReceivedInvite currentUserId userId = do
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
            invites.id,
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

selectInvite :: PG r m => D.InviteId -> m (Either Text D.Invite)
selectInvite inviteId = do
  res <- withConn $ \c -> query c q (Only inviteId)
  case res of
    [invite] ->
      return $ Right invite
    _ ->
      return $ Left ""
  where
    q = [sql|SELECT id, sender_id, recipient_id FROM invites WHERE id = ?|]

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
      |]