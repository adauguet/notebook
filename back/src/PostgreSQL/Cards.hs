{-# LANGUAGE TupleSections #-}

module PostgreSQL.Cards where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

-- insert

insertCards :: PG r m => D.CurrentUserId -> [D.CardData] -> m (Either Text ())
insertCards cUId cards = do
  res <- try $
    withTrans $ \connection ->
      let uId = D.toUserId cUId in
      mapM (insertCard' connection uId) cards
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert cards: " <> tshow e
    Right _ ->
      return $ Right ()

insertCard' :: Connection -> D.UserId -> D.CardData -> IO D.CardId
insertCard' connection uId card = do
  [Only cardId] :: [Only D.CardId] <- insertCardData connection uId card
  _ <- insertCardPhoneNumbers connection cardId (D.cardPhoneNumbers card)
  _ <- insertCardEmails connection cardId (D.cardEmails card)
  _ <- insertCardAddresses connection cardId (D.cardAddresses card)
  return cardId

insertCard :: PG r m => D.UserId -> D.CardData -> m (Either Text D.CardId)
insertCard cUId card = do
  res <- try $ withConn $ \connection ->
    insertCard' connection cUId card
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert card: " <> tshow e
    Right cardId ->
      return $ Right cardId

insertCardData :: Connection -> D.UserId -> D.CardData -> IO [Only D.CardId]
insertCardData connection uId (D.CardData prefix givenName middleName familyName previousFamilyName suffix nickname _ _ _ note) =
  query
    connection
    [sql|INSERT INTO cards (user_id, prefix, given_name, middle_name, family_name, previous_family_name, suffix, nickname, note) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?) RETURNING id|]
    (uId, prefix, givenName, middleName, familyName, previousFamilyName, suffix, nickname, note)

insertCardPhoneNumbers :: Connection -> D.CardId -> [D.PhoneNumber] -> IO ()
insertCardPhoneNumbers connection cardId phoneNumbers = do
  _ <- executeMany
    connection
    [sql|INSERT INTO cards_phone_numbers (card_id, phone_number) VALUES (?, ?)|]
    $ map (cardId,) phoneNumbers
  return ()

insertCardEmails :: Connection -> D.CardId -> [D.Email] -> IO ()
insertCardEmails connection cardId emails = do
  _ <- executeMany
    connection
    [sql|INSERT INTO cards_emails (card_id, email) VALUES (?, ?)|]
    $ map (cardId,) emails
  return ()

insertCardAddresses :: Connection -> D.CardId -> [D.Address] -> IO ()
insertCardAddresses connection cardId addresses = do
  _ <- executeMany
    connection
    [sql|INSERT INTO cards_addresses (card_id, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?)|]
    $ map (\(D.Address street streetLine2 postalCode city country) -> (cardId, street, streetLine2, postalCode, city, country)) addresses
  return ()

-- update

updateCard :: PG r m => D.CurrentUserId -> D.CardId -> D.CardData -> m (Either Text ())
updateCard cUId cardId card = do
  res <- try $
    withTrans $ \connection -> do
      updateCardData connection cUId cardId card

      deleteCardPhoneNumbers connection cardId
      insertCardPhoneNumbers connection cardId (D.cardPhoneNumbers card)

      deleteCardEmails connection cardId
      insertCardEmails connection cardId (D.cardEmails card)

      deleteCardAddresses connection cardId
      insertCardAddresses connection cardId (D.cardAddresses card)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not update card" <> tshow e
    Right _ ->
      return $ Right ()

updateCardData :: Connection -> D.CurrentUserId -> D.CardId -> D.CardData -> IO ()
updateCardData connection cUId cardId (D.CardData prefix givenName middleName familyName previousFamilyName suffix nickname _ _ _ note) = do
  _ <- execute
    connection
    [sql|
      UPDATE cards
      SET
        prefix = ?,
        given_name = ?,
        middle_name = ?,
        family_name = ?,
        previous_family_name = ?,
        suffix = ?,
        nickname = ?,
        note = ?
      WHERE id = ?
        AND user_id = ?
    |]
    (prefix, givenName, middleName, familyName, previousFamilyName, suffix, nickname, note, cardId, cUId)
  return ()

deleteCardPhoneNumbers :: Connection -> D.CardId -> IO ()
deleteCardPhoneNumbers connection cardId = do
  _ <- execute connection [sql|DELETE FROM cards_phone_numbers WHERE card_id = ?|] (Only cardId)
  return ()

deleteCardEmails :: Connection -> D.CardId -> IO ()
deleteCardEmails connection cardId = do
  _ <- execute connection [sql|DELETE FROM cards_emails WHERE card_id = ?|] (Only cardId)
  return ()

deleteCardAddresses :: Connection -> D.CardId -> IO ()
deleteCardAddresses connection cardId = do
  _ <- execute connection [sql|DELETE FROM cards_addresses WHERE card_id = ?|] (Only cardId)
  return ()

deleteCard :: PG r m => D.CurrentUserId -> D.CardId -> m (Either Text ())
deleteCard userId cardId = do
  res <- try $ withConn $ \connection ->
    execute connection [sql|DELETE FROM cards WHERE id = ? AND user_id = ?|] (cardId, userId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not delete card: " <> tshow e
    Right _ ->
      return $ Right ()