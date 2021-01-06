module APISpec where

import ClassyPrelude
import qualified Domain.Types as D
import Fixture
import Katip
import Network.Wai
import qualified Scotty.API as API
import qualified Scotty.Config as API
import Test.Hspec
import Test.Hspec.Wai (get, post, shouldRespondWith, with)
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
      it "should reject too short password" $
        post "/account" [json|{"email":"person19@example.com","password":"pass","first_name":"First","last_name":"LAST"}|]
          `shouldRespondWith` 400

    let successFixture =
          emptyFixture
            { _register = \_ -> return $ Right ()
            }
    with (app successFixture) $ do
      it "should accept correct JSON" $
        post
          "/account"
          [json|{
            "email":"person19@example.com",
            "password":"abcdefghijklmnopqrstuvwxyz",
            "first_name":"First",
            "last_name":"LAST",
            "should_use_email":true
          }|]
          `shouldRespondWith` 200

data AuthServiceFixture m = Fixture
  { _register :: D.AccountData -> m (Either D.RegistrationError ()),
    _verifyEmail :: D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ()),
    _login :: D.Auth -> m (Either D.LoginError (D.CurrentUser, D.SessionId)),
    _deleteAccount :: D.UserId -> D.SessionId -> D.Auth -> m (Either D.AccountDeletionError ()),
    _logout :: D.UserId -> D.SessionId -> m (Either D.LogoutError ()),
    _forgotPassword :: D.Email -> m (Either D.ForgotPasswordError ()),
    _resetPassword :: D.ResetPasswordData -> m (Either D.ResetPasswordError ()),
    _authenticate :: D.SessionId -> m (Either Text D.UserId),
    _getUserDetails :: D.UserId -> m (Either Text D.UserDetails),
    _setUserDetails :: D.UserId -> D.UserDetails -> m (Either Text ()),
    _searchUsers :: D.UserId -> Text -> m [D.User],
    _fetchPerson :: D.UserId -> D.UserId -> m (Either Text D.Person),
    _createRequest :: D.UserId -> D.UserId -> m (Either D.CreateRequestError ()),
    _fetchAllRequestsSent :: D.UserId -> m [D.RequestedUser],
    _fetchAllRequestsReceived :: D.UserId -> m [D.RequestingUser],
    _setRequestAccepted :: D.UserId -> D.UserId -> m (Either Text ()),
    _setRequestIgnored :: D.UserId -> D.UserId -> m (Either Text ()),
    _fetchContacts :: D.UserId -> m [D.Contact],
    _fetchContactDetails :: D.UserId -> D.UserId -> m (Either Text D.UserDetails),
    _getUser :: D.UserId -> m (Either Text D.User),
    _searchDirectory :: D.UserId -> Text -> m (Either Text [D.DirectoryUser]),
    _getUsersCount :: m (Either Text Int),
    _cancelRequest :: D.UserId -> D.UserId -> m (Either Text ()),
    _getCounters :: D.UserId -> m (Either Text D.Counters)
  }

emptyFixture :: AuthServiceFixture IO
emptyFixture =
  Fixture
    { _register = const unimplemented,
      _verifyEmail = const unimplemented,
      _login = const unimplemented,
      _deleteAccount = const unimplemented,
      _logout = const unimplemented,
      _forgotPassword = const unimplemented,
      _resetPassword = const unimplemented,
      _authenticate = const unimplemented,
      _getUserDetails = const unimplemented,
      _setUserDetails = const unimplemented,
      _searchUsers = const unimplemented,
      _fetchPerson = const unimplemented,
      _createRequest = const unimplemented,
      _fetchAllRequestsSent = const unimplemented,
      _fetchAllRequestsReceived = const unimplemented,
      _setRequestAccepted = const unimplemented,
      _setRequestIgnored = const unimplemented,
      _fetchContacts = const unimplemented,
      _fetchContactDetails = const unimplemented,
      _getUser = const unimplemented,
      _searchDirectory = const unimplemented,
      _getUsersCount = unimplemented,
      _cancelRequest = const unimplemented,
      _getCounters = const unimplemented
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

instance D.AuthService App where
  register = dispatch1 _register
  verifyEmail = dispatch2 _verifyEmail
  login = dispatch1 _login
  deleteAccount = dispatch3 _deleteAccount
  logout = dispatch2 _logout
  forgotPassword = dispatch1 _forgotPassword
  resetPassword = dispatch1 _resetPassword
  authenticate = dispatch1 _authenticate

  getUserDetails = dispatch1 _getUserDetails
  setUserDetails = dispatch2 _setUserDetails
  searchUsers = dispatch2 _searchUsers
  fetchPerson = dispatch2 _fetchPerson

  createRequest = dispatch2 _createRequest
  fetchAllRequestsSent = dispatch1 _fetchAllRequestsSent
  fetchAllRequestsReceived = dispatch1 _fetchAllRequestsReceived
  setRequestAccepted = dispatch2 _setRequestAccepted
  setRequestIgnored = dispatch2 _setRequestIgnored

  fetchContacts = dispatch1 _fetchContacts
  fetchContactDetails = dispatch2 _fetchContactDetails

  getUser = dispatch1 _getUser
  searchDirectory = dispatch2 _searchDirectory
  getUsersCount = dispatch0 _getUsersCount
  cancelRequest = dispatch2 _cancelRequest
  getCounters = dispatch1 _getCounters

testConfig :: API.Config
testConfig =
  API.Config
    { API.configPort = 3000,
      API.configSecure = False,
      API.configOrigins = ["http://localhost:8000"]
    }