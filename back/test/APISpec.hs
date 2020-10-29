module APISpec where

import ClassyPrelude
import Domain.Types
import Fixture
import Katip
import Log
import Network.Wai
import qualified Scotty.API as API
import qualified Scotty.Config as API
import Test.Hspec
import Test.Hspec.Wai
import Test.Hspec.Wai.JSON

spec :: Spec
spec = do
  describe "GET /health" $ do
    with (app emptyFixture) $ do
      it "should respond with 200" $
        get "/health"
          `shouldRespondWith` 200

  describe "POST /account" $ do
    with (app emptyFixture) $ do
      it "should reject malformed JSON" $
        post "/account" ""
          `shouldRespondWith` 400
      it "should reject incorrect email" $
        post "/account" [json|{"email":"email","password":"passwordpasswordpassword"}|]
          `shouldRespondWith` 400
      it "should reject too short password email" $
        post "/account" [json|{"email":"person19@example.com","password":"password"}|]
          `shouldRespondWith` 400

    let successFixture =
          emptyFixture
            { _register = \_ -> return $ Right ()
            }
    with (app successFixture) $ do
      it "should accept correct JSON" $
        post "/account" [json|{"email":"person19@example.com","password":"abcdefghijklmnopqrstuvwxyz"}|]
          `shouldRespondWith` 200

data Fixture m = Fixture
  { _register :: Auth -> m (Either RegistrationError ()),
    _verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ()),
    _login :: Auth -> m (Either LoginError SessionId),
    _connect :: Email -> SessionId -> m (Either ConnectionError ())
  }

emptyFixture :: Fixture IO
emptyFixture =
  Fixture
    { _register = const unimplemented,
      _verifyEmail = const unimplemented,
      _login = const unimplemented,
      _connect = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (Fixture IO) (KatipContextT IO) a
  }
  deriving (Applicative, Functor, Monad, MonadReader (Fixture IO), MonadIO, Katip, KatipContext)

app :: Fixture IO -> IO Application
app fixture = do
  le <- initLogEnv "Notebook" "test"
  let runner = runKatipContextT le () mempty . flip runReaderT fixture . unApp
  API.app testConfig runner

instance AuthService App where
  register = dispatch _register
  verifyEmail = dispatch2 _verifyEmail
  login = dispatch _login
  connect = dispatch2 _connect

testConfig :: API.Config
testConfig =
  API.Config
    { API.configPort = 3000,
      API.configSecure = False
    }