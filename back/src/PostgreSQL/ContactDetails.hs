module PostgreSQL.ContactDetails where

import ClassyPrelude hiding (try)
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common
import Control.Exception.Safe

selectDetailedContacts :: PG r m => D.CurrentUserId -> m [D.ContactUser]
selectDetailedContacts uId = do
  withConn $ \connection ->
    query
      connection
      [sql| SELECT
                users.id,
                users.prefix,
                users.given_name,
                users.middle_name,
                users.family_name,
                users.previous_family_name,
                users.suffix,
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
              ORDER BY UPPER(users.family_name), UPPER(users.given_name)
        |]
      (Only uId)

selectContactDetails :: PG r m => D.CurrentUserId -> D.UserId -> m (Either Text D.ContactUser)
selectContactDetails userId contactId = do
  res <- try $ withTrans $ \connection -> do
    [(uId, prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL)] <- selectContactDetails' connection userId contactId
    emails <- selectContactEmails connection contactId
    phoneNumbers <- selectContactPhoneNumbers connection contactId
    addresses <- selectContactAddresses connection contactId
    return $ D.ContactUser' uId prefix givenName middleName familyName previousFamilyName suffix avatarURL phoneNumbers emails addresses
  case res of
    Right contact -> do
      return $ Right contact
    Left (e :: SomeException) ->
      return $ Left $ "could not fetch contact: " <> tshow e

selectContactDetails' :: (FromRow r) => Connection -> D.CurrentUserId -> D.UserId -> IO [r]
selectContactDetails' connection uId contactId =
  query
    connection
    [sql| SELECT
              users.id,
              users.prefix,
              users.given_name,
              users.middle_name,
              users.family_name,
              users.previous_family_name,
              users.suffix,
              users.avatar_url
            FROM contacts_view contacts
            INNER JOIN users ON contacts.contact_id = users.id
            WHERE contacts.user_id = ?
              AND contacts.contact_id = ?
        |]
    (uId, contactId)

selectContactEmails :: Connection -> D.UserId -> IO [D.Email]
selectContactEmails connection contactId =
  query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only contactId)

selectContactPhoneNumbers :: Connection -> D.UserId -> IO [D.PhoneNumber]
selectContactPhoneNumbers connection contactId =
  query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only contactId)

selectContactAddresses :: Connection -> D.UserId -> IO [D.Address]
selectContactAddresses connection contactId =
  query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only contactId)

selectContactsCount :: PG r m => D.CurrentUserId -> m (Either Text Int)
selectContactsCount uId = do
  res <- withConn $ \connection -> try $ query connection [sql| SELECT COUNT(*) FROM contacts_view WHERE user_id = ?|] (Only uId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not get contacts count: " <> tshow e
    Right [Only count] ->
      return $ Right count
    Right _ ->
      return $ Left "coult not get contacts count: expected an int."
