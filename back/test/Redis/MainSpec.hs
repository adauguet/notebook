module Redis.MainSpec where

import ClassyPrelude
import qualified Domain.Types as D
import Redis.Main
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = do
  describe "isSessionValid" $ do
    it "should return True if session is valid" $ do
      email <- randomEmail
      runTestApp
        ( do
            Just sId <- newSession email
            isSessionValid email sId
        )
        `shouldReturn` (Just True)
    it "should return False if session is invalid" $ do
      let sId = D.SessionId "invadlid session"
      email <- randomEmail
      runTestApp (isSessionValid email sId) `shouldReturn` (Just False)

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState $ runReaderT action

randomEmail :: IO D.Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ D.mkEmail email