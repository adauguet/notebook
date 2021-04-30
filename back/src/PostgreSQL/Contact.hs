module PostgreSQL.Contact where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

getContacts :: PG r m => D.UserId -> m [D.Contact]
getContacts uId = do
  withConn $ \connection ->
    query
      connection
      [sql| SELECT
                users.id,
                users.first_name,
                users.last_name,
                users.avatar_url,
                COALESCE(phone_numbers_.contact_phone_numbers, '{}'),
                COALESCE(emails_.contact_emails, '{}'),
                COALESCE(addresses_.contact_addresses, '{}')
              FROM (SELECT contact_id FROM contacts_view contacts WHERE contacts.user_id = ?) AS contacts
              LEFT JOIN users ON contacts.contact_id = users.id
              LEFT JOIN (
                SELECT
                  user_id,
                  array_agg(emails.email) AS contact_emails
                FROM emails
                GROUP BY user_id
              ) AS emails_ ON contacts.contact_id = emails_.user_id
              LEFT JOIN (
                SELECT
                  user_id,
                  array_agg(phone_numbers.phone_number) AS contact_phone_numbers
                FROM phone_numbers
                GROUP BY user_id
              ) AS phone_numbers_ ON contacts.contact_id = phone_numbers_.user_id
              LEFT JOIN (
                SELECT
                  user_id,
                  array_agg(
                    json_build_object(
                      'street', street,
                      'street_line_2', street_line_2,
                      'postal_code', postal_code,
                      'city', city,
                      'country', country
                    )
                  ) AS contact_addresses
                FROM addresses
                GROUP BY user_id
              ) AS addresses_ ON contacts.contact_id = addresses_.user_id
              ORDER BY UPPER(users.last_name), UPPER(users.first_name)
        |]
      (Only uId)

getContactDetails :: PG r m => D.UserId -> D.UserId -> m (Either Text D.UserDetails)
getContactDetails userId contactId = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              users.first_name,
              users.last_name,
              users.avatar_url
            FROM contacts_view contacts
            INNER JOIN users ON contacts.contact_id = users.id
            WHERE contacts.user_id = ?
              AND contacts.contact_id = ?
        |]
      (userId, contactId)
  case res of
    [(firstName, lastName, avatarURL)] -> do
      emails <- getContactEmails contactId
      phoneNumbers <- getContactPhoneNumbers contactId
      addresses <- getContactAddresses contactId
      return $ Right $ D.UserDetails firstName lastName avatarURL emails phoneNumbers addresses
    more ->
      return $ Left $ "Expected one contact, got more" ++ tshow (length more)

getContactEmails :: PG r m => D.UserId -> m [D.Email]
getContactEmails contactId =
  do withConn $ \connection -> query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only contactId)

getContactPhoneNumbers :: PG r m => D.UserId -> m [D.PhoneNumber]
getContactPhoneNumbers contactId =
  do withConn $ \connection -> query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only contactId)

getContactAddresses :: PG r m => D.UserId -> m [D.Address]
getContactAddresses contactId =
  do withConn $ \connection -> query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only contactId)

getContactsCount :: PG r m => D.UserId -> m (Either Text Int)
getContactsCount uId = do
  res <- withConn $ \c -> try $ query c q (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get contacts count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "coult not get contacts count: expected an int."
  where
    q = [sql| SELECT COUNT(*) FROM contacts_view WHERE user_id = ?|]
