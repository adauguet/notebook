module PostgreSQL.Invite where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertInvite :: PG r m => D.UserId -> D.Email -> m (Either D.CreateInviteError ())
insertInvite uId email = do
  res <- withConn $ \connection -> try $ execute connection q (uId, email)
  case res of
    Right _ ->
      return $ Right ()
    Left (e :: SomeException) ->
      return $ Left $ D.CreateInviteErrorCouldNotCreateInvite $ tshow e
  where
    q = [sql| INSERT INTO invites (sender_id, email) VALUES (?, ?)|]

selectInvitesSendersIds :: PG r m => D.Email -> m (Either Text [D.UserId])
selectInvitesSendersIds email = do
  res <- withConn $ \connection -> try $ query connection q (Only email)
  case res of
    Right users ->
      return $ Right users
    Left (e :: SomeException) ->
      return $ Left $ "could not select invites: " <> tshow e
  where
    q =
      [sql|
          SELECT
            id,
            first_name,
            last_name,
            email
          FROM (SELECT sender_id FROM invites WHERE email = ?) AS invites
          LEFT JOIN users ON invites.sender_id = users.id
          |]

deleteInvites :: PG r m => D.Email -> m (Either Text ())
deleteInvites email = do
  res <- withConn $ \connection -> try $ execute connection q (Only email)
  case res of
    Right _ ->
      return $ Right ()
    Left (e :: SomeException) ->
      return $ Left $ "could not delete invites: " <> tshow e
  where
    q = [sql|DELETE FROM invites WHERE email = ?|]
