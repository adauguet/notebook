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

    it "should validate verification code" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp (addAuth auth vCode >> setEmailVerified email vCode) `shouldReturn` Right ()

    it "should return already verified" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp (addAuth auth vCode >> setEmailVerified email vCode >> setEmailVerified email vCode) `shouldReturn` Left D.EmailVerificationErrorEmailAlreadyVerified

    it "should return invalid code" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      invalidCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp (addAuth auth vCode >> setEmailVerified email invalidCode) `shouldReturn` Left D.EmailVerificationErrorInvalidCode

    it "should return invalid email" $ do
      vCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      invalidEmail <- randomEmail
      runTestApp (addAuth auth vCode >> setEmailVerified invalidEmail vCode) `shouldReturn` Left D.EmailVerificationErrorInvalidEmail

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

randomEmail :: IO D.Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ D.mkEmail email