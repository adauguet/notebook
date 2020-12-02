{-# LANGUAGE LambdaCase #-}

module PostgreSQL.AuthSpec where

import ClassyPrelude
import Data.Either
import Database.PostgreSQL.Simple
import qualified Domain.Types as D
import Fixture
import Katip
import PostgreSQL.Auth
import PostgreSQL.Common
import qualified PostgreSQL.Config as PG
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = beforeAll initDB $ do
  let firstName = "Antoine"
      lastName = "DAUGUET"
      salt = D.Salt $ encodeUtf8 "salt"
      hashedPassword = D.HashedPassword $ encodeUtf8 "password"
  describe "insertUser" $ do
    it "should return email taken if the email already exists" $ do
      email <- randomEmail
      runTestApp (insertUser email hashedPassword salt firstName lastName >> insertUser email hashedPassword salt firstName lastName) `shouldReturn` Left D.RegistrationErrorEmailTaken

    it "should return nothing if everything is ok" $ do
      email <- randomEmail
      runTestApp $ do
        val <- insertUser email hashedPassword salt firstName lastName
        liftIO $ val `shouldSatisfy` (\e -> isRight e)

  describe "setEmailVerified" $ do
    it "should validate verification code" $ do
      email <- randomEmail
      runTestApp $ do
        Right vCode <- insertUser email hashedPassword salt firstName lastName
        val <- setEmailVerified email vCode
        liftIO $ val `shouldBe` Right ()

    it "should return already verified" $ do
      email <- randomEmail
      runTestApp $ do
        Right vCode <- insertUser email hashedPassword salt firstName lastName
        _ <- setEmailVerified email vCode
        val <- setEmailVerified email vCode
        liftIO $ val `shouldBe` Left D.EmailVerificationErrorEmailAlreadyVerified

    it "should return invalid code" $ do
      invalidCode <- stringRandomIO "[A-Za-z0-9]{20}"
      email <- randomEmail
      runTestApp (insertUser email hashedPassword salt firstName lastName >> setEmailVerified email invalidCode) `shouldReturn` Left D.EmailVerificationErrorInvalidCode

    it "should return invalid email" $ do
      email <- randomEmail
      invalidEmail <- randomEmail
      runTestApp $ do
        Right vCode <- insertUser email hashedPassword salt firstName lastName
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
  void $ execute_ conn "TRUNCATE TABLE users RESTART IDENTITY"
  close conn
  withState testConfig (const $ return ())