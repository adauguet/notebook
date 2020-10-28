module SendGridSpec where

import ClassyPrelude
import qualified Domain.Types as D
import Fixture
import qualified SendGrid as SG
import Test.Hspec

spec :: Spec
spec = describe "SendGrid" $ do
  describe "verifyURL" $ do
    it "should be formed correctly" $ do
      let vCode = "test_code"
      email <- randomEmail
      SG.verifyURL email vCode `shouldBe` "http://localhost:8000/account/verify?email=" ++ (unpack $ D.rawEmail email) ++ "&code=test_code"

  describe "resetURL" $ do
    it "should be formed correctly" $ do
      let token = "test_token"
      email <- randomEmail
      SG.resetURL email token `shouldBe` "http://localhost:8000/login/reset?email=" ++ (unpack $ D.rawEmail email) ++ "&token=test_token"