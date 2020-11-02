module APISpec where

import ClassyPrelude
import Domain.Types
import Domain.User
import Fixture
import Katip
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
        post "/account" [json|{"email":"email","password":"passwordpasswordpassword","first_name":"First","last_name":"LAST"}|]
          `shouldRespondWith` 400
      it "should reject too short password email" $
        post "/account" [json|{"email":"person19@example.com","password":"password","first_name":"First","last_name":"LAST"}|]
          `shouldRespondWith` 400

    let successFixture =
          emptyFixture
            { _register = \_ _ -> return $ Right ()
            }
    with (app successFixture) $ do
      it "should accept correct JSON" $
        post "/account" [json|{"email":"person19@example.com","password":"abcdefghijklmnopqrstuvwxyz","first_name":"First","last_name":"LAST"}|]
          `shouldRespondWith` 200

data AuthServiceFixture m = Fixture
  { _register :: Auth -> User -> m (Either RegistrationError ()),
    _verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ()),
    _login :: Auth -> m (Either LoginError (UserId, User, SessionId)),
    _connect :: UserId -> SessionId -> m (Either ConnectionError ()),
    _deleteAccount :: UserId -> Auth -> m (Either AccountDeletionError ()),
    _logout :: UserId -> SessionId -> m (Either LogoutError ()),
    _forgotPassword :: Email -> m (Either ForgotPasswordError ()),
    _resetPassword :: Email -> Password -> ResetToken -> m (Either ResetPasswordError ()),
    _getUsers :: m (Either () [User]),
    _getUser :: UserId -> m (Either () User)
  }

emptyFixture :: AuthServiceFixture IO
emptyFixture =
  Fixture
    { _register = const unimplemented,
      _verifyEmail = const unimplemented,
      _login = const unimplemented,
      _connect = const unimplemented,
      _deleteAccount = const unimplemented,
      _logout = const unimplemented,
      _forgotPassword = const unimplemented,
      _resetPassword = const unimplemented,
      _getUsers = unimplemented,
      _getUser = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (AuthServiceFixture IO) (KatipContextT IO) a
  }
  deriving (Applicative, Functor, Monad, MonadReader (AuthServiceFixture IO), MonadIO, Katip, KatipContext)

app :: AuthServiceFixture IO -> IO Application
app fixture = do
  le <- initLogEnv "Notebook" "test"
  let runner = runKatipContextT le () mempty . flip runReaderT fixture . unApp
  API.app testConfig runner

instance AuthService App where
  register = dispatch2 _register
  verifyEmail = dispatch2 _verifyEmail
  login = dispatch1 _login
  connect = dispatch2 _connect
  deleteAccount = dispatch2 _deleteAccount
  logout = dispatch2 _logout
  forgotPassword = dispatch1 _forgotPassword
  resetPassword = dispatch3 _resetPassword
  getUsers = dispatch0 _getUsers
  getUser = dispatch1 _getUser

testConfig :: API.Config
testConfig =
  API.Config
    { API.configPort = 3000,
      API.configSecure = False
    }