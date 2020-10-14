module PostgreSQL.Main where

import ClassyPrelude
import Data.Has
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import PostgreSQL.Config

type PG r m = (Has Connection r, MonadIO m, MonadReader r m)

withState :: Config -> (Connection -> IO a) -> IO a
withState config action = do
  conn <- connectPostgreSQL $ connectionString config
  action conn

withConn :: PG r m => (Connection -> IO a) -> m a
withConn action = do
  connection <- asks getter
  liftIO $ action connection

addAuth :: PG r m => D.Auth -> D.VerificationCode -> m (Either D.RegistrationError ())
addAuth (D.Auth email password) vCode = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
  result <- withConn $ \connection -> try $ execute connection q (rawEmail, rawPassword, vCode)
  case result of
    Right _ -> return $ Right ()
    Left err@SqlError {sqlState = state, sqlErrorMsg = msg} ->
      if state == "23505" && "users_email_key" `isInfixOf` msg
        then return $ Left D.RegistrationErrorEmailTaken
        else return $ Left $ D.RegistrationErrorUnknown $ pack $ show err
  where
    q = "insert into users (email, password, email_verification_code, is_email_verified) values (?, ?, ?, false)"
