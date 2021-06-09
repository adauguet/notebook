module PostgreSQL.ContactCard where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.FromRow
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

data PGContactCardData = PGContactCardData
  { pgContactCardDataId :: D.CardId,
    pgContactCardDataPrefix :: Text,
    pgContactCardDataGivenName :: Text,
    pgContactCardDataMiddleName :: Text,
    pgContactCardDataFamilyName :: Text,
    pgContactCardDataPreviousFamilyName :: Text,
    pgContactCardDataSuffix :: Text,
    pgContactCardDataNickname :: Text,
    pgContactCardDataNote :: Text,
    pgContactCardDataImageURL :: Maybe Text
  }
  deriving (Show, Eq, Generic)

selectContactCardDatas :: Connection -> D.CurrentUserId -> IO [PGContactCardData]
selectContactCardDatas connection uId =
  query
    connection
    [sql|SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, nickname, note, image_url FROM cards WHERE user_id = ?|]
    (Only uId)

selectContactCardData :: Connection -> D.CurrentUserId -> D.CardId -> IO [PGContactCardData]
selectContactCardData connection currentUserId cardId = do
  query
    connection
    [sql|SELECT id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, nickname, note, image_url FROM cards WHERE user_id = ? AND id = ?|]
    (currentUserId, cardId)

selectContactCard :: PG r m => D.CurrentUserId -> D.CardId -> m (Either Text D.Card)
selectContactCard currentUserId cardId = do
  res <- try $ withConn $ \connection -> do
    [contactCardData] <- selectContactCardData connection currentUserId cardId
    hydrateCard connection contactCardData
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select contact card" <> tshow e
    Right contactCard ->
      return $ Right contactCard

hydrateCard :: Connection -> PGContactCardData -> IO D.Card
hydrateCard connection (PGContactCardData cardId prefix givenName middleName familyName previousFamilyName suffix nickname note imageURL) = do
  phoneNumbers <- selectCardPhoneNumbers connection cardId
  emails <- selectCardEmails connection cardId
  addresses <- selectCardAddresses connection cardId
  return $ D.Card cardId prefix givenName middleName familyName previousFamilyName suffix nickname phoneNumbers emails addresses note imageURL

instance FromRow PGContactCardData where
  fromRow = PGContactCardData <$> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field <*> field

selectCardPhoneNumbers :: Connection -> D.CardId -> IO [D.PhoneNumber]
selectCardPhoneNumbers connection cardId =
  query connection [sql|SELECT phone_number FROM cards_phone_numbers WHERE card_id = ?|] (Only cardId)

selectCardEmails :: Connection -> D.CardId -> IO [D.Email]
selectCardEmails connection cardId =
  query connection [sql|SELECT email FROM cards_emails WHERE card_id = ?|] (Only cardId)

selectCardAddresses :: Connection -> D.CardId -> IO [D.Address]
selectCardAddresses connection cardId =
  query connection [sql|SELECT street, street_line_2, postal_code, city, country FROM cards_addresses WHERE card_id = ?|] (Only cardId)