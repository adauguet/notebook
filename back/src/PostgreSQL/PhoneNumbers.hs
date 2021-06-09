{-# LANGUAGE TupleSections #-}

module PostgreSQL.PhoneNumbers where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

deletePhoneNumbers :: PG r m => CurrentUserId -> m (Either Text ())
deletePhoneNumbers uId = do
  res <- try $ withConn $ \connection ->
    execute
      connection
      [sql| DELETE FROM phone_numbers WHERE user_id = ?|]
      (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not delete user phone numbers" <> tshow e
    Right _ ->
      return $ Right ()

insertPhoneNumbers :: PG r m => CurrentUserId -> [PhoneNumber] -> m (Either Text ())
insertPhoneNumbers uId phoneNumbers = do
  res <- try $ withConn $ \connection ->
    executeMany
      connection
      [sql|INSERT INTO phone_numbers (user_id, phone_number) VALUES (?, ?)|]
      $ map (uId,) phoneNumbers
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert user phone numbers" <> tshow e
    Right _ ->
      return $ Right ()