module PostgreSQL.Contact where

import ClassyPrelude
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

getContacts :: PG r m => D.UserId -> m [D.Contact]
getContacts (D.UserId userId) = do
  do
    withConn $ \connection ->
      query
        connection
        [sql| SELECT DISTINCT ON (users.id)
                users.id,
                users.first_name,
                users.last_name,
                emails.email,
                phone_numbers.phone_number
              FROM contacts_view contacts
              INNER JOIN users ON contact_id = users.id
              LEFT JOIN emails ON users.id = emails.user_id
              LEFT JOIN phone_numbers ON users.id = phone_numbers.user_id
              WHERE contacts.user_id = ?
              ORDER BY users.id, emails.id
        |]
        (Only userId)

getContactDetails :: PG r m => D.UserId -> D.ContactId -> m (Either Text D.ContactDetails)
getContactDetails userId contactId = do
  res <- withConn $ \connection ->
    query
      connection
      [sql| SELECT
              users.first_name,
              users.last_name
            FROM contacts_view contacts
            INNER JOIN users ON contacts.contact_id = users.id
            WHERE contacts.user_id = ?
              AND contacts.contact_id = ?
        |]
      (userId, contactId)
  case res of
    [(firstName, lastName)] -> do
      emails <- getContactEmails contactId
      phoneNumbers <- getContactPhoneNumbers contactId
      addresses <- getContactAddresses contactId
      return $ Right $ D.ContactDetails firstName lastName emails phoneNumbers addresses
    more ->
      return $ Left $ "Expected one contact, got more" ++ tshow (length more)

getContactEmails :: PG r m => D.ContactId -> m [D.Email]
getContactEmails contactId = do
  do withConn $ \connection -> query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only contactId)

getContactPhoneNumbers :: PG r m => D.ContactId -> m [D.PhoneNumber]
getContactPhoneNumbers contactId = do
  do withConn $ \connection -> query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only contactId)

getContactAddresses :: PG r m => D.ContactId -> m [D.Address]
getContactAddresses contactId = do
  do withConn $ \connection -> query connection [sql|SELECT street, street_line2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only contactId)