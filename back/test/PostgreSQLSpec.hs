{-# LANGUAGE OverloadedStrings #-}

module PostgreSQLSpec where

import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import PostgreSQL
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = beforeAll initDB $ do
  describe "register" $
    it "should return email taken if the email already exists" $ do
      auth <- randomAuth
      runTestApp (register auth >> register auth) `shouldReturn` Left D.RegistrationErrorEmailTaken

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState $ runReaderT action

initDB :: IO ()
initDB = do
  conn <- connectPostgreSQL "postgresql://localhost"
  void $ execute_ conn "drop database if exists notebook_test_auth"
  void $ execute_ conn "create database notebook_test_auth"
  close conn
  withState (const $ return ())

randomAuth :: IO D.Auth
randomAuth = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $
    either (error . show) id $
      D.Auth <$> D.mkEmail email <*> D.mkPassword "abcdefghijklmnopqrstuvwxyz"