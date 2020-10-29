module PostgreSQL.AuthSpec where

import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Types as D
import Fixture
import Katip
import PostgreSQL.Auth
import qualified PostgreSQL.Config as PG
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = beforeAll initDB $ do
  describe "addAuth" $ do
    it "should return email taken if the email already exists" $ do
      auth <- randomAuth
      runTestApp (addAuth auth >> addAuth auth) `shouldReturn` Left D.RegistrationErrorEmailTaken

    it "should return nothing if everything is ok" $ do
      auth <- randomAuth
      runTestApp $ do
        val <- addAuth auth
        liftIO $
          val
            `shouldSatisfy` ( \res -> case res of
                                Right _ -> True
                                Left _ -> False
                            )

  describe "setEmailVerified" $ do
    it "should validate verification code" $ do
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp $ do
        Right vCode <- addAuth auth
        val <- setEmailVerified email vCode
        liftIO $ val `shouldBe` Right ()

    it "should return already verified" $ do
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp $ do
        Right vCode <- addAuth auth
        _ <- setEmailVerified email vCode
        val <- setEmailVerified email vCode
        liftIO $ val `shouldBe` Left D.EmailVerificationErrorEmailAlreadyVerified

    it "should return invalid code" $ do
      invalidCode <- stringRandomIO "[A-Za-z0-9]{20}"
      auth <- randomAuth
      let email = D.authEmail auth
      runTestApp (addAuth auth >> setEmailVerified email invalidCode) `shouldReturn` Left D.EmailVerificationErrorInvalidCode

    it "should return invalid email" $ do
      auth <- randomAuth
      invalidEmail <- randomEmail
      runTestApp $ do
        Right vCode <- addAuth auth
        val <- setEmailVerified invalidEmail vCode
        liftIO $ val `shouldBe` Left D.EmailVerificationErrorInvalidEmail

runTestApp :: ReaderT Connection (KatipContextT IO) a -> IO a
runTestApp action = do
  le <- initLogEnv "Notebook" "test"
  withState testConfig $ runKatipContextT le () mempty . runReaderT action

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
  void $ execute_ conn $ "TRUNCATE TABLE auths RESTART IDENTITY"
  close conn
  withState testConfig (const $ return ())