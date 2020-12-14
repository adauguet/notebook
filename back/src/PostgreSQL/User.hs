{-# LANGUAGE TupleSections #-}

module PostgreSQL.User where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

selectUserDetails :: PG r m => UserId -> m (Either () UserDetails)
selectUserDetails uId = do
  do
    withTrans $ \connection -> do
      users <- query connection [sql|SELECT first_name, last_name FROM users WHERE id = ?|] (Only uId)
      emails <- query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only uId)
      phoneNumbers <- query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only uId)
      addresses <- query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only uId)
      case users of
        [(firstName, lastName)] ->
          return $ Right $ UserDetails firstName lastName emails phoneNumbers addresses
        _ ->
          return $ Left ()

updateUserDetails :: PG r m => UserId -> UserDetails -> m (Either Text ())
updateUserDetails uId (UserDetails firstName lastName emails phoneNumbers addresses) = do
  res <- try $
    withTrans $ \connection -> do
      -- update user first name and last name
      _ <-
        execute
          connection
          [sql|UPDATE users SET first_name = ?, last_name = ? WHERE id = ?|]
          (firstName, lastName, uId)

      -- update emails
      _ <-
        execute
          connection
          [sql|DELETE FROM emails WHERE user_id = ?|]
          (Only uId)
      _ <-
        executeMany
          connection
          [sql|INSERT INTO emails (user_id, email) VALUES (?, ?)|]
          $ map (uId,) emails

      -- update phone numbers
      _ <-
        execute
          connection
          [sql|DELETE FROM phone_numbers WHERE user_id = ?|]
          (Only uId)
      _ <-
        executeMany
          connection
          [sql|INSERT INTO phone_numbers (user_id, phone_number) VALUES (?, ?)|]
          $ map (uId,) phoneNumbers

      -- update addresses
      _ <-
        execute
          connection
          [sql|DELETE FROM addresses WHERE user_id = ?|]
          (Only uId)
      _ <-
        executeMany
          connection
          [sql|INSERT INTO addresses (user_id, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?)|]
          $ map (\(Address street streetLine2 postalCode city country) -> (uId, street, streetLine2, postalCode, city, country)) addresses

      return ()
  case res of
    Left (e :: SomeException) ->
      return $ Left $ tshow e
    Right _ ->
      return $ Right ()

selectUsers :: PG r m => UserId -> Text -> m [User]
selectUsers cUserId string = do
  if string == ""
    then return []
    else do
      withConn $ \connection -> do query connection q (cUserId, string)
  where
    q =
      [sql|
            SELECT
              id,
              first_name,
              last_name
            FROM users
            WHERE id != ? AND f_unaccent(first_name || ' ' || last_name) %> f_unaccent(?)
            LIMIT 5
          |]

selectUser :: PG r m => UserId -> UserId -> m (Either Text User)
selectUser _ pId = do
  res <- withConn $ \connection -> do query connection q (Only pId)
  case res of
    [user] ->
      return $ Right user
    _ ->
      return $ Left ""
  where
    q =
      [sql|
            SELECT
              id,
              first_name,
              last_name
            FROM users
            WHERE id = ?
          |]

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
