module PostgreSQL.Main where

import ClassyPrelude
import Data.Has
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import PostgreSQL.Config

type State = Connection

type PG r m = (Has State r, MonadIO m, MonadReader r m)

withState :: Config -> (Connection -> IO a) -> IO a
withState config action = do
  let connStr = connectionString config
  conn <- connectPostgreSQL connStr
  action conn

withConn :: PG r m => (Connection -> IO a) -> m a
withConn action = do
  connection <- asks getter
  liftIO $ action connection

register :: PG r m => D.Auth -> m (Either D.RegistrationError Int)
register (D.Auth email password) = do
  let rawEmail = D.rawEmail email
      rawPassword = D.rawPassword password
  result <- withConn $ \connection -> try $ query connection q (rawEmail, rawPassword)
  case result of
    Right [Only uId] -> return $ Right uId
    Right _ -> return $ Left D.RegistrationErrorIdNotReturned
    Left SqlError {sqlState = state, sqlErrorMsg = msg} ->
      if state == "23505" && "users_email_key" `isInfixOf` msg
        then return $ Left D.RegistrationErrorEmailTaken
        else return $ Left D.RegistrationErrorUnknown
  where
    q = "insert into users (email, password) values (?, ?) returning id"
