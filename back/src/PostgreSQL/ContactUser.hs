module PostgreSQL.ContactUser where

import ClassyPrelude hiding (try)
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D

data PGContactUserData = PGContactUserData
  { pgContactUserDataId :: D.UserId,
    pgContactUserDataPrefix :: Maybe Text,
    pgContactUserDataGivenName :: Text,
    pgContactUserDataMiddleName :: Maybe Text,
    pgContactUserDataFamilyName :: Text,
    pgContactUserDataPreviousFamilyName :: Maybe Text,
    pgContactUserDataSuffix :: Maybe Text,
    pgContactUserDataAvatarURL :: Maybe Text
  }
  deriving (Show, Eq, Generic)

instance FromRow PGContactUserData where
  fromRow = PGContactUserData <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

hydrateUser :: Connection -> PGContactUserData -> IO D.ContactUser
hydrateUser connection (PGContactUserData uId prefix givenName middleName familyName previousFamilyName suffix avatarURL) = do
  phoneNumbers <- selectUserPhoneNumbers connection uId
  emails <- selectUserEmails connection uId
  addresses <- selectUserAddresses connection uId
  return $ D.ContactUser' uId prefix givenName middleName familyName previousFamilyName suffix avatarURL phoneNumbers emails addresses

selectContactUsers' :: Connection -> D.CurrentUserId -> IO [PGContactUserData]
selectContactUsers' connection uId =
  query
    connection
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
      FROM contacts_view contacts
      INNER JOIN users ON contacts.contact_id = users.id
      WHERE contacts.user_id = ?
    |]
    (Only uId)

selectUserPhoneNumbers :: Connection -> D.UserId -> IO [D.PhoneNumber]
selectUserPhoneNumbers connection uId =
  query connection [sql|SELECT phone_number FROM phone_numbers WHERE user_id = ?|] (Only uId)

selectUserEmails :: Connection -> D.UserId -> IO [D.Email]
selectUserEmails connection uId =
  query connection [sql|SELECT email FROM emails WHERE user_id = ?|] (Only uId)

selectUserAddresses :: Connection -> D.UserId -> IO [D.Address]
selectUserAddresses connection uId =
  query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM addresses WHERE user_id = ?|] (Only uId)