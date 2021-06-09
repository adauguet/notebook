{-# LANGUAGE TupleSections #-}

module PostgreSQL.Emails where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

insertEmail :: PG r m => UserId -> Email -> m (Either Text ())
insertEmail uId email = do
  res <- try $ withConn $ \connection -> do execute connection q (uId, email)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert email: " <> tshow e
    Right _ ->
      return $ Right ()
  where
    q = [sql|INSERT INTO emails (user_id, email) VALUES (?, ?)|]

deleteEmails :: PG r m => CurrentUserId -> m (Either Text ())
deleteEmails uId = do
  res <- try $ withConn $ \connection ->
    execute
      connection
      [sql| DELETE FROM emails WHERE user_id = ?|]
      (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not delete user emails" <> tshow e
    Right _ ->
      return $ Right ()

insertEmails :: PG r m => CurrentUserId -> [Email] -> m (Either Text ())
insertEmails uId emails = do
  res <- try $ withConn $ \connection ->
    executeMany
      connection
      [sql|INSERT INTO emails (user_id, email) VALUES (?, ?)|]
      $ map (uId,) emails
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert user emails" <> tshow e
    Right _ ->
      return $ Right ()