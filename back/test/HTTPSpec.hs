{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}

module HTTPSpec where

import ClassyPrelude
import Fixture
import Test.Hspec
import Test.Hspec.Wai

spec :: Spec
spec = describe "POST /user" $ do
  with (app emptyFixture) $ do
    it "should respond with 200" $
      get "/health"
        `shouldRespondWith` 200
  with (app emptyFixture) $ do
    it "should reject malformed JSON" $
      post "/user" ""
        `shouldRespondWith` 400
