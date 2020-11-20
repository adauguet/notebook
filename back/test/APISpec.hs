module APISpec where

import ClassyPrelude
import qualified Domain.Types as D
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
        post
          "/account"
          [json|{
            "email":"person19@example.com",
            "password":"abcdefghijklmnopqrstuvwxyz",
            "first_name":"First",
            "last_name":"LAST",
            "emails":[],
            "phone_numbers":[]
          }|]
          `shouldRespondWith` 200

data AuthServiceFixture m = Fixture
  { _register :: D.Auth -> D.CurrentUser -> m (Either D.RegistrationError ()),
    _verifyEmail :: D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ()),
    _login :: D.Auth -> m (Either D.LoginError (D.CurrentUserId, D.CurrentUser, D.SessionId)),
    _connect :: D.CurrentUserId -> D.SessionId -> m (Either D.ConnectionError D.CurrentUser),
    _deleteAccount :: D.CurrentUserId -> D.Auth -> m (Either D.AccountDeletionError ()),
    _logout :: D.CurrentUserId -> D.SessionId -> m (Either D.LogoutError ()),
    _forgotPassword :: D.Email -> m (Either D.ForgotPasswordError ()),
    _resetPassword :: D.Email -> D.Password -> D.ResetToken -> m (Either D.ResetPasswordError ()),
    _getUserDetails :: D.CurrentUserId -> m (Either () D.UserDetails),
    _setUserDetails :: D.CurrentUserId -> D.UserDetails -> m (Either Text ()),
    _searchUsers :: D.CurrentUserId -> Text -> m [D.User],
    _fetchPerson :: D.CurrentUserId -> D.UserId -> m (Either Text D.Person),
    _createRequest :: D.CurrentUserId -> D.UserId -> m (Either D.RequestError ()),
    _fetchAllRequestsSent :: D.CurrentUserId -> m [D.SentRequest],
    _fetchAllRequestsReceived :: D.CurrentUserId -> m [D.ReceivedRequest],
    _setRequestAccepted :: D.CurrentUserId -> D.RequestId -> m (Either Text ()),
    _setRequestDenied :: D.CurrentUserId -> D.RequestId -> m (Either Text ()),
    _fetchContacts :: D.CurrentUserId -> m [D.Contact],
    _fetchContactDetails :: D.CurrentUserId -> D.UserId -> m (Either Text D.UserDetails)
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
      _getUserDetails = const unimplemented,
      _setUserDetails = const unimplemented,
      _searchUsers = const unimplemented,
      _fetchPerson = const unimplemented,
      _createRequest = const unimplemented,
      _fetchAllRequestsSent = const unimplemented,
      _fetchAllRequestsReceived = const unimplemented,
      _setRequestAccepted = const unimplemented,
      _setRequestDenied = const unimplemented,
      _fetchContacts = const unimplemented,
      _fetchContactDetails = const unimplemented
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
  register = dispatch2 _register
  verifyEmail = dispatch2 _verifyEmail
  login = dispatch1 _login
  connect = dispatch2 _connect
  deleteAccount = dispatch2 _deleteAccount
  logout = dispatch2 _logout
  forgotPassword = dispatch1 _forgotPassword
  resetPassword = dispatch3 _resetPassword

  getUserDetails = dispatch1 _getUserDetails
  setUserDetails = dispatch2 _setUserDetails
  searchUsers = dispatch2 _searchUsers
  fetchPerson = dispatch2 _fetchPerson

  createRequest = dispatch2 _createRequest
  fetchAllRequestsSent = dispatch1 _fetchAllRequestsSent
  fetchAllRequestsReceived = dispatch1 _fetchAllRequestsReceived
  setRequestAccepted = dispatch2 _setRequestAccepted
  setRequestDenied = dispatch2 _setRequestDenied

  fetchContacts = dispatch1 _fetchContacts
  fetchContactDetails = dispatch2 _fetchContactDetails

testConfig :: API.Config
testConfig =
  API.Config
    { API.configPort = 3000,
      API.configSecure = False
    }