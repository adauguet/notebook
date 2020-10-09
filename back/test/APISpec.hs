{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}

module APISpec where

import ClassyPrelude
import Fixture
import Test.Hspec
import Test.Hspec.Wai
import Test.Hspec.Wai.JSON

spec :: Spec
spec =
  describe "API" $ do
    describe "GET /health" $ do
      with (app emptyFixture) $ do
        it "should respond with 200" $
          get "/health"
            `shouldRespondWith` 200

    describe "POST /user" $ do
      with (app emptyFixture) $ do
        it "should reject malformed JSON" $
          post "/user" ""
            `shouldRespondWith` 400
        it "should reject incorrect email" $
          post "/user" [json|{"email":"email","password":"passwordpasswordpassword"}|]
            `shouldRespondWith` 400
        it "should reject too short password email" $
          post "/user" [json|{"email":"person19@example.com","password":"password"}|]
            `shouldRespondWith` 400

      let successFixture =
            emptyFixture
              { _register = \_ -> return $ Right 1
              }
      with (app successFixture) $ do
        it "should accept correct JSON" $
          post "/user" [json|{"email":"person19@example.com","password":"passwordpasswordpassword"}|]
            `shouldRespondWith` 200
