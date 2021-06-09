{-# LANGUAGE TupleSections #-}

module PostgreSQL.User where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import Domain.Types
import PostgreSQL.Common

selectCurrentUserDetails :: PG r m => CurrentUserId -> m (Either Text CurrentUserDetails)
selectCurrentUserDetails uId =
  do
    withTrans $ \connection -> do
      users <- query connection [sql|SELECT prefix, given_name, middle_name, family_name, previous_family_name, suffix, avatar_url, has_completed_onboarding FROM users WHERE id = ?|] (Only uId)
      phoneNumbers <- query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only uId)
      emails <- query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only uId)
      addresses <- query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only uId)
      case users of
        [(prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, hasCompletedOnboarding)] ->
          return $ Right $ CurrentUserDetails uId prefix givenName middleName familyName previousFamilyName suffix avatarURL hasCompletedOnboarding phoneNumbers emails addresses
        _ ->
          return $ Left "could not select user details"

selectDirectoryUsers :: PG r m => CurrentUserId -> Text -> m (Either Text [DirectoryUser])
selectDirectoryUsers uId searchString = do
  case searchString of
    "" -> return $ Right []
    string -> do
      xs <- withConn $ \c -> query c q (uId, uId, uId, string)
      return $
        Right $
          fmap
            ( \(id_, prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, mSentRequestId, mSendRequestCreatedAt, mSentRequestAcceptedAt, mReceivedRequestId, mReceivedRequestCreatedAt, mReceivedRequestAcceptedAt, mReceivedRequestDeniedAt) ->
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
                 in DirectoryUser id_ prefix givenName middleName familyName previousFamilyName suffix avatarURL status
            )
            xs
  where
    q =
      [sql|
            SELECT
              users.id,
              users.prefix,
              users.given_name,
              users.middle_name,
              users.family_name,
              users.previous_family_name,
              users.suffix,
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
              AND f_unaccent(given_name || ' ' || family_name) %> f_unaccent(?)
            ORDER BY family_name, given_name
          |]

selectDirectoryUsers2 :: PG r m => CurrentUserId -> Text -> m (Either Text [DirectoryUser2])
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
              users.prefix,
              users.given_name,
              users.middle_name,
              users.family_name,
              users.previous_family_name,
              users.suffix,
              users.avatar_url
            FROM users
            LEFT JOIN (SELECT * FROM contacts_view WHERE user_id = ?) AS contacts ON users.id = contacts.contact_id
            WHERE contacts.contact_id IS NULL
              AND users.id != ?
              AND f_unaccent(users.given_name || ' ' || users.family_name) %> f_unaccent(?)
            ORDER BY users.family_name, users.given_name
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
    q = [sql|SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, avatar_url, email FROM users WHERE id = ?|]

selectCurrentUser :: PG r m => CurrentUserId -> m (Either Text CurrentUser)
selectCurrentUser pId = do
  res <- try $ withConn $ \connection -> query connection q (Only pId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select current user: " <> tshow e
    Right [user] ->
      return $ Right user
    Right list ->
      return $ Left $ "could not select current user: expected 1, got " <> tshow (length list) <> " instead."
  where
    q = [sql|SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, avatar_url, email, password, salt, email_verification_code, is_email_verified FROM users WHERE id = ?|]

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
    q = [sql|SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, avatar_url, email FROM users WHERE email = ?|]

updateHasCompletedOnboarding :: PG r m => CurrentUserId -> m (Either Text ())
updateHasCompletedOnboarding uId = do
  res <- try $ withConn $ \connection -> execute connection q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not update has_completed_onboarding: " <> tshow e
    Right _ ->
      return $ Right ()
  where q = [sql|UPDATE users SET has_completed_onboarding = 'true' WHERE id = ?|]