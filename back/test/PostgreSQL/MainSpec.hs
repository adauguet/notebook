module PostgreSQL.MainSpec where

import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import qualified PostgreSQL.Config as PG
import PostgreSQL.Main
import Test.Hspec (Spec, beforeAll, describe, it, shouldReturn)
import Text.StringRandom

spec :: Spec
spec = beforeAll initDB $ do
  describe "register" $ do
    it "should return email taken if the email already exists" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      runTestApp (addAuth auth vCode >> addAuth auth vCode) `shouldReturn` Left D.RegistrationErrorEmailTaken
    it "should return nothing if everything is ok" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      runTestApp (addAuth auth vCode) `shouldReturn` Right ()

runTestApp :: ReaderT Connection IO a -> IO a
runTestApp action =
  withState testConfig $ runReaderT action

testConfig :: PG.Config
testConfig =
  PG.Config
    { PG.configHost = "localhost",
      PG.configDatabaseName = "notebook_test_auth",
      PG.configUser = "",
      PG.configPort = 5432,
      PG.configPassword = ""
    }

initDB :: IO ()
initDB = do
  conn <- connectPostgreSQL "host='localhost' dbname='notebook_test_auth'"
  void $ execute_ conn $ "TRUNCATE TABLE users RESTART IDENTITY"
  close conn
  withState testConfig (const $ return ())

randomAuth :: IO D.Auth
randomAuth = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  password <- stringRandomIO "[A-Za-z0-9]{20}"
  return $
    either (error . show) id $
      D.Auth <$> D.mkEmail email <*> D.mkPassword password