module PostgreSQLSpec where

import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import qualified PostgreSQL.Config as PG
import PostgreSQL.Main
import Test.Hspec (Spec, beforeAll, describe, it, shouldReturn)
import Text.StringRandom

spec :: Spec
spec = beforeAll initDB $ do
  describe "register" $
    it "should return email taken if the email already exists" $ do
      auth <- randomAuth
      runTestApp (register auth >> register auth) `shouldReturn` Left D.RegistrationErrorEmailTaken

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState testConfig $ runReaderT action

dbName :: Query
dbName = "notebook_test_auth"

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
  conn <- connectPostgreSQL (PG.connectionString testConfig)
  void $ execute_ conn $ "drop database if exists " ++ dbName
  void $ execute_ conn $ "create database " ++ dbName
  close conn
  withState testConfig (const $ return ())

randomAuth :: IO D.Auth
randomAuth = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  password <- stringRandomIO "[A-Za-z0-9]{20}"
  return $
    either (error . show) id $
      D.Auth <$> D.mkEmail email <*> D.mkPassword password