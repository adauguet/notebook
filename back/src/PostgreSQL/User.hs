{-# LANGUAGE TupleSections #-}

module PostgreSQL.User where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

selectUserDetails :: PG r m => UserId -> m (Either Text UserDetails)
selectUserDetails uId = do
  do
    withTrans $ \connection -> do
      users <- query connection [sql|SELECT first_name, last_name, avatar_url FROM users WHERE id = ?|] (Only uId)
      emails <- query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only uId)
      phoneNumbers <- query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only uId)
      addresses <- query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only uId)
      case users of
        [(firstName, lastName, avatar_url)] ->
          return $ Right $ UserDetails firstName lastName avatar_url emails phoneNumbers addresses
        _ ->
          return $ Left "could not select user details"

updateUserDetails :: PG r m => UserId -> UserDetails -> m (Either Text ())
updateUserDetails uId (UserDetails firstName lastName _ emails phoneNumbers addresses) = do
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

selectDirectoryUsers :: PG r m => UserId -> Text -> m (Either Text [DirectoryUser])
selectDirectoryUsers uId searchString = do
  case searchString of
    "" -> return $ Right []
    string -> do
      xs <- withConn $ \c -> query c q (uId, uId, uId, string)
      return $
        Right $
          fmap
            ( \(id_, firstName, lastName, avatarURL, mSentRequestId, mSendRequestCreatedAt, mSentRequestAcceptedAt, mReceivedRequestId, mReceivedRequestCreatedAt, mReceivedRequestAcceptedAt, mReceivedRequestDeniedAt) ->
                let mSentRequest = case (mSentRequestId, mSendRequestCreatedAt) of
                      (Just sentRequestId, Just sentRequestCreatedAt) ->
                        Just $ SentRequest sentRequestId sentRequestCreatedAt
                      _ ->
                        Nothing
                    mReceivedRequest = case (mReceivedRequestId, mReceivedRequestCreatedAt) of
                      (Just receivedRequestId, Just receivedRequestCreatedAt) ->
                        Just $ ReceivedRequest receivedRequestId receivedRequestCreatedAt mReceivedRequestDeniedAt
                      _ ->
                        Nothing
                    status = case (mSentRequestAcceptedAt, mReceivedRequestAcceptedAt) of
                      (Just since, Nothing) ->
                        DirectoryUserStatusContact since
                      (Nothing, Just since) ->
                        DirectoryUserStatusContact since
                      _ ->
                        case (mSentRequest, mReceivedRequest) of
                          (Nothing, Just receivedRequest) ->
                            DirectoryUserStatusRequestingUser receivedRequest
                          (Just sentRequest, Nothing) ->
                            DirectoryUserStatusRequestedUser sentRequest
                          _ ->
                            DirectoryUserStatusUser
                 in DirectoryUser id_ firstName lastName avatarURL status
            )
            xs
  where
    q =
      [sql|
            SELECT
              users.id,
              users.first_name,
              users.last_name,
              users.avatar_url,
              sent_requests.id,
              sent_requests.created_at,
              sent_requests.accepted_at,
              received_requests.id,
              received_requests.created_at,
              received_requests.accepted_at,
              received_requests.denied_at
            FROM users
            LEFT JOIN requests AS sent_requests
              ON sent_requests.recipient_id = users.id AND sent_requests.sender_id = ?
            LEFT JOIN requests AS received_requests
              ON received_requests.sender_id = users.id AND received_requests.recipient_id = ?
            WHERE users.id != ?
              AND received_requests.denied_at IS NULL
              AND f_unaccent(first_name || ' ' || last_name) %> f_unaccent(?)
            ORDER BY last_name, first_name
          |]

selectDirectoryUsers2 :: PG r m => UserId -> Text -> m (Either Text [DirectoryUser2])
selectDirectoryUsers2 uId searchString = do
  case searchString of
    "" -> return $ Right []
    string -> do
      res <- try $ withConn $ \c -> query c q (uId, uId, string)
      case res of
        Left (e :: SomeException) ->
          return $ Left $ "could not select user: " <> tshow e
        Right users ->
          return $ Right users
  where
    q =
      [sql|
            SELECT
              users.id,
              users.first_name,
              users.last_name,
              users.avatar_url
            FROM users
            LEFT JOIN (SELECT * FROM contacts_view WHERE user_id = ?) AS contacts ON users.id = contacts.contact_id
            WHERE contacts.contact_id IS NULL
              AND users.id != ?
              AND f_unaccent(users.first_name || ' ' || users.last_name) %> f_unaccent(?)
            ORDER BY users.last_name, users.first_name
          |]

selectUser :: PG r m => UserId -> m (Either Text User)
selectUser pId = do
  res <- try $ withConn $ \connection -> query connection q (Only pId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select user: " <> tshow e
    Right [user] ->
      return $ Right user
    Right list ->
      return $ Left $ "could not select user: expected 1, got " <> tshow (length list) <> " instead."
  where
    q = [sql|SELECT id, first_name, last_name, avatar_url, email FROM users WHERE id = ?|]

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

selectUsersCount :: PG r m => m (Either Text Int)
selectUsersCount = do
  res <- try $ withConn $ \connection -> query_ connection q
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select users count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right list ->
      return $ Left $ "could not select users count: expected 1, got " <> tshow (length list) <> " instead"
  where
    q = [sql|SELECT COUNT(1) FROM users|]

selectUserByEmail :: PG r m => Email -> m (Either SelectUserByEmailError User)
selectUserByEmail email = do
  res <- try $ withConn $ \connection -> query connection q (Only email)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ SelectUserByEmailErrorUnexpected $ tshow e
    Right [] ->
      return $ Left SelectUserByEmailErrorNotFound
    Right [user] ->
      return $ Right user
    Right list ->
      return $ Left $ SelectUserByEmailMultipleResults (length list)
  where
    q = [sql|SELECT id, first_name, last_name, avatar_url, email FROM users WHERE email = ?|]
