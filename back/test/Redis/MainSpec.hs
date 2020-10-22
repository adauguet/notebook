module Redis.MainSpec where

import ClassyPrelude
import Domain.Types
import Redis.Main
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = do
  describe "newSession" $ do
    it "should create a new session" $ do
      sId <- fmap SessionId $ stringRandomIO "[A-Za-z0-9]{32}"
      email <- randomEmail
      runTestApp (newSession email sId) `shouldReturn` (Just sId)
  describe "isSessionValid" $ do
    it "should return True if session is valid" $ do
      sId <- fmap SessionId $ stringRandomIO "[A-Za-z0-9]{32}"
      email <- randomEmail
      runTestApp (newSession email sId >> isSessionValid email sId) `shouldReturn` (Just True)
    it "should return False if session is invalid" $ do
      let sId = SessionId "invadlid session"
      email <- randomEmail
      runTestApp (isSessionValid email sId) `shouldReturn` (Just False)

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState $ runReaderT action

randomEmail :: IO Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ mkEmail email