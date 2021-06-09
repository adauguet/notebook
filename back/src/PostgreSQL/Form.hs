module PostgreSQL.Form where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Data.UUID
import Data.UUID.V4
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertForm :: PG r m => D.CurrentUserId -> D.FormData -> m (Either Text D.FormId)
insertForm currentUserId (D.FormData title message) = do
  uuid <- liftIO nextRandom
  res <- try $
    withConn $ \connection -> do
      query
        connection
        [sql|INSERT INTO forms (user_id, uuid, title, message) VALUES (?, ?, ?, ?) RETURNING id|]
        (currentUserId, uuid, title, message)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert email: " <> tshow e
    Right [fId] ->
      return $ Right fId
    Right _ ->
      return $ Left "could not insert form: more than one result returned."

selectForm :: PG r m => D.FormId -> m (Either Text D.Form)
selectForm fId = do
  let _ = [sql|SELECT COUNT(1) FROM form_answers WHERE form_id = ?|]
  res <- try $
    withConn $ \connection -> do
      query
        connection
        [sql|
          SELECT
            users.id,
            prefix,
            given_name,
            middle_name,
            family_name,
            previous_family_name,
            suffix,
            avatar_url,
            email,
            uuid,
            title,
            message,
            forms.created_at,
            (SELECT COUNT(id) FROM form_answers WHERE form_id = ?) AS count
          FROM (SELECT user_id, uuid, title, message FROM forms WHERE id = ?) AS forms
          INNER JOIN users on forms.user_id = users.id
       |]
        (fId, fId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select form: " <> tshow e
    Right [(uId, prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, email, uuidStr, title, message, createdAt, count)] -> do
      let user = D.User uId prefix givenName middleName familyName previousFamilyName suffix avatarURL email
      case Data.UUID.fromString uuidStr of
        Just uuid ->
          return $ Right $ D.Form fId user uuid title message createdAt count
        Nothing ->
          return $ Left $ "could not parse uuid:" <> ClassyPrelude.fromString uuidStr
    Right _ ->
      return $ Left "could not select form: more than one form returned."

selectFormByUUID :: PG r m => UUID -> m (Either Text D.Form)
selectFormByUUID uuid = do
  res <- try $
    withConn $ \connection -> do
      query
        connection
        [sql|
          SELECT
            forms.id,
            users.id,
            prefix,
            given_name,
            middle_name,
            family_name,
            previous_family_name,
            suffix,
            avatar_url,
            email,
            title,
            message,
            forms.created_at,
            count
          FROM (
            SELECT
              forms.id,
              user_id,
              title,
              message,
              forms.created_at,
              count(form_answers.id) as count
            FROM forms
            LEFT JOIN form_answers ON form_answers.form_id = forms.id
            WHERE uuid = ?
            GROUP BY forms.id, user_id, title, message
          ) AS forms
          INNER JOIN users on forms.user_id = users.id
        |]
        (Only uuid)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select form: " <> tshow e
    Right [(fId, uId, prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, email, title, message, createdAt, count)] -> do
      let user = D.User uId prefix givenName middleName familyName previousFamilyName suffix avatarURL email
      return $ Right $ D.Form fId user uuid title message createdAt count
    Right _ ->
      return $ Left "could not select form: more than one form returned."

selectForms :: PG r m => D.CurrentUserId -> m (Either Text [D.Form])
selectForms cUId = do
  res <- try $
    withConn $ \connection -> do
      query
        connection
        [sql|
          SELECT
            forms.id,
            users.id,
            prefix,
            given_name,
            middle_name,
            family_name,
            previous_family_name,
            suffix,
            avatar_url,
            email,
            uuid,
            title,
            message,
            forms.created_at,
            count
          FROM (
            SELECT
              forms.id,
              user_id,
              uuid,
              title,
              message,
              forms.created_at,
              count(form_answers.id) as count
            FROM forms
            LEFT JOIN form_answers ON form_answers.form_id = forms.id
            WHERE user_id = ?
            GROUP BY forms.id, user_id, title, message
          ) AS forms
          INNER JOIN users on forms.user_id = users.id
        |]
        (Only cUId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select form: " <> tshow e
    Right rows -> do
      let forms =
            mapMaybe
              ( \(fId, uId, prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, email, uuidStr, title, message, createdAt, count) ->
                  let user = D.User uId prefix givenName middleName familyName previousFamilyName suffix avatarURL email
                   in (\uuid -> D.Form fId user uuid title message createdAt count) <$> Data.UUID.fromString uuidStr
              )
              rows
      return $ Right forms

insertFormAnswer :: PG r m => D.FormId -> D.FormAnswerData -> m (Either Text ())
insertFormAnswer formId (D.FormAnswerData name (D.Address street streetLine2 postalCode city country)) = do
  res <- try $
    withConn $ \connection ->
      execute
        connection
        [sql|INSERT INTO form_answers (form_id, name, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?, ?)|]
        (formId, name, street, streetLine2, postalCode, city, country)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert email: " <> tshow e
    Right _ ->
      return $ Right ()

selectFormAnswers :: PG r m => D.FormId -> m (Either Text [D.FormAnswer])
selectFormAnswers fId = do
  res <- try $
    withConn $ \connection ->
      query connection [sql|
        SELECT name, street, street_line_2, postal_code, city, country, created_at
        FROM form_answers
        WHERE form_id = ?
        ORDER BY created_at
      |] (Only fId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select form answers: " <> tshow e
    Right answers ->
      return $ Right answers