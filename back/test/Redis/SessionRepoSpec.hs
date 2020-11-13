module Redis.SessionRepoSpec where

import ClassyPrelude
import qualified Domain.Types as D
import Redis.Common
import Redis.SessionRepo
import Test.Hspec
import Text.StringRandom

spec :: Spec
spec = do
  let userId = D.UserId 2
      user = D.User "Jean-Pierre" "RAFFARIN"
  describe "isSessionValid" $ do
    it "should return True if session is valid" $ do
      runTestApp
        ( do
            Just sessionId <- newSession userId user
            isSessionValid userId sessionId
        )
        `shouldReturn` (Just $ D.User "Jean-Pierre" "RAFFARIN")
    it "should return False if session is invalid" $ do
      let sId = D.SessionId "invalid session"
      runTestApp (isSessionValid userId sId) `shouldReturn` (Nothing)

runTestApp :: ReaderT State IO a -> IO a
runTestApp action =
  withState $ runReaderT action

randomEmail :: IO D.Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ D.mkEmail email