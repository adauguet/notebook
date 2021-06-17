module PostgreSQL.FormAnswers where

import ClassyPrelude hiding (try)
import Control.Exception.Safe
import Database.PostgreSQL.Simple
import Database.PostgreSQL.Simple.SqlQQ
import qualified Domain.Types as D
import PostgreSQL.Common

insertFormAnswer :: PG r m => D.FormId -> D.FormAnswerData -> m (Either Text ())
insertFormAnswer formId (D.FormAnswerData situation lastName (D.Address street streetLine2 postalCode city country)) = do
  res <- try $
    withConn $ \connection ->
      case situation of
        D.Single firstName ->
          execute
            connection
            [sql|INSERT INTO form_answers (form_id, first_name1, last_name, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?, ?, ?)|]
            (formId, firstName, lastName, street, streetLine2, postalCode, city, country)
        D.Couple firstName1 firstName2 ->
          execute
            connection
            [sql|INSERT INTO form_answers (form_id, first_name1, first_name2, last_name, street, street_line_2, postal_code, city, country) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)|]
            (formId, firstName1, firstName2, lastName, street, streetLine2, postalCode, city, country)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not insert form answsers: " <> tshow e
    Right _ ->
      return $ Right ()

selectFormAnswers :: PG r m => D.FormId -> m (Either Text [D.FormAnswerRow])
selectFormAnswers fId = do
  res <- try $
    withConn $ \connection ->
      query connection [sql|
        SELECT first_name1, first_name2, last_name, street, street_line_2, postal_code, city, country, created_at
        FROM form_answers
        WHERE form_id = ?
        ORDER BY created_at
      |] (Only fId)
  case res of
    Left (e :: SomeException) ->
      return $ Left $ "could not select form answers: " <> tshow e
    Right answers ->
      return $ Right answers