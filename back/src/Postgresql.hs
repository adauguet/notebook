module PostgreSQL where

import ClassyPrelude
import Data.Aeson
import Data.Has
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D

type State = Connection

type PG r m = (Has State r, MonadIO m, MonadReader r m)

withState :: (Connection -> IO a) -> IO a
withState action = do
  conn <- connectPostgreSQL "dbname='notebook' user='adauguet'"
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

data Config = Config
  { configDatabaseName :: String,
    configUser :: String
  }
  deriving (Generic)

instance FromJSON Config