module PostgreSQL.User where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

selectUserDetails :: PG r m => UserId -> m (Either () UserDetails)
selectUserDetails (UserId userId) = do
  user <- withTrans $ \connection -> do
    users <- query connection [sql|SELECT first_name, last_name FROM users WHERE id = ?|] (Only userId)
    emails <- query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only userId)
    phoneNumbers <- query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only userId)
    case users of
      [(firstName, lastName)] ->
        return $ Right $ UserDetails firstName lastName emails phoneNumbers
      _ ->
        return $ Left ()
  return user

updateUserDetails :: PG r m => UserId -> UserDetails -> m (Either Text ())
updateUserDetails userId (UserDetails firstName lastName emails phoneNumbers) = do
  res <- try $
    withTrans $ \connection -> do
      -- update user first name and last name
      _ <-
        execute
          connection
          [sql|UPDATE users SET first_name = ?, last_name = ? WHERE id = ?|]
          (firstName, lastName, userId)

      -- update emails
      _ <-
        execute
          connection
          [sql|DELETE FROM emails WHERE user_id = ?|]
          (Only userId)
      _ <-
        executeMany
          connection
          [sql|INSERT INTO emails (user_id, email) VALUES (?, ?)|]
          $ map (\email -> (userId, email)) emails

      -- update phone numbers
      _ <-
        execute
          connection
          [sql|DELETE FROM phone_numbers WHERE user_id = ?|]
          (Only userId)
      _ <-
        executeMany
          connection
          [sql|INSERT INTO phone_numbers (user_id, phone_number) VALUES (?, ?)|]
          $ map (\phoneNumber -> (userId, phoneNumber)) phoneNumbers

      return ()
  case res of
    Left (e :: SomeException) ->
      return $ Left $ tshow e
    Right _ ->
      return $ Right ()