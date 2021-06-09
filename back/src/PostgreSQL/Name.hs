module PostgreSQL.Name where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

updateCurrentUserName :: PG r m => CurrentUserId -> Name -> m (Either Text ())
updateCurrentUserName uId (Name prefix givenName middleName familyName previousFamilyName suffix) = do
  res <- try $ withConn $ \connection ->
    execute
      connection
      [sql|
        UPDATE users
        SET
          prefix = ?,
          given_name = ?,
          middle_name = ?,
          family_name = ?,
          previous_family_name = ?,
          suffix = ?
        WHERE id = ?
      |]
      (prefix, givenName, middleName, familyName, previousFamilyName, suffix, uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not update current user name" <> tshow e
    Right _ ->
      return $ Right ()