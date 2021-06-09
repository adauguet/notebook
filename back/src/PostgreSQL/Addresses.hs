module PostgreSQL.Addresses where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

deleteAddresses :: PG r m => CurrentUserId -> m (Either Text ())
deleteAddresses uId = do
  res <- try $
    withConn $ \connection ->
      execute
        connection
        [sql| DELETE FROM addresses WHERE user_id = ?|]
        (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not delete user addresses" <> tshow e
    Right _ ->
      return $ Right ()

insertAddresses :: PG r m => CurrentUserId -> [Address] -> m (Either Text ())
insertAddresses uId addresses = do
  res <- try $
    withConn $ \connection ->
      executeMany
        connection
        [sql|INSERT INTO addresses (user_id, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?)|]
        $ map (\(Address street streetLine2 postalCode city country) -> (uId, street, streetLine2, postalCode, city, country)) addresses
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert user addresses" <> tshow e
    Right _ ->
      return $ Right ()