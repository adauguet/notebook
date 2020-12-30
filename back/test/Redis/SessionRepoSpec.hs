module Redis.SessionRepoSpec where

import ClassyPrelude
import qualified Domain.Types as D
import Redis.Common
import Redis.SessionRepo
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = do
  let uId = D.UserId 2
  describe "isSessionValid" $ do
    it "should return user id if session is valid" $ do
      runTestApp
        ( do
            Just sessionId <- newSession uId
            isSessionValid sessionId
        )
        `shouldReturn` (Just uId)
    it "should return Nothing if session is invalid" $ do
      let sId = D.SessionId "invalid session"
      runTestApp (isSessionValid sId) `shouldReturn` Nothing

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState $ runReaderT action

randomEmail :: IO D.Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ D.mkEmail email