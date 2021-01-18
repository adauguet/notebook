module Domain.ServiceSpec where

import ClassyPrelude
import Domain.Service
import qualified Domain.Types as D
import Fixture
import Test.Hspec

spec :: Spec
spec = do
  let email = either (error . show) id $ D.mkEmail "abc@123.com"
      password = either (error . show) id $ D.mkPassword "abcDEF123abcDEF123abcDEF123"
      firstName = "Antoine"
      lastName = "DAUGUET"
      hashedPassword = D.HashedPassword $ encodeUtf8 "password"
      salt = D.Salt $ encodeUtf8 "salt"
      accountData = D.AccountData email password firstName lastName
      auth = D.Auth email password
      currentUser = D.CurrentUser (D.UserId 1) firstName lastName email hashedPassword salt "vCode" True
      user = D.User (D.UserId 1) firstName lastName email
  describe "register" $ do
    it "should notify email verification upon successful registration" $ do
      tvar <- newTVarIO Nothing
      let fixture =
            emptyFixture
              { _generateSalt = \_ -> return $ D.Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ D.HashedPassword "hashed password",
                _insertUser = \_ _ _ _ _ -> return $ Right (D.UserId 1, "vcode"),
                _insertEmail = \_ _ -> return $ Right (),
                _selectInvitesSendersIds = \_ -> return $ Right [],
                _insertRequest = \_ _ -> return $ Right (),
                _deleteInvites = \_ -> return $ Right (),
                _selectUser = \_ -> return $ Right user,
                _notifyEmailVerification = \u vCode -> atomically . writeTVar tvar $ Just (u, vCode),
                _notifyNewAccountCreated = \_ _ -> return ()
              }
      runApp fixture (register accountData) `shouldReturn` Right ()
      readTVarIO tvar `shouldReturn` Just (user, "vcode")
    it "should create requests when previously invited" $ do
      invites_tvar <- newTVarIO Nothing
      requests_tvar <- newTVarIO Nothing
      let fixture =
            emptyFixture
              { _generateSalt = \_ -> return $ D.Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ D.HashedPassword "hashed password",
                _insertUser = \_ _ _ _ _ -> return $ Right (D.UserId 2, "vcode"),
                _insertEmail = \_ _ -> return $ Right (),
                _selectInvitesSendersIds = \_ -> do
                  Just (uId, _) <- readTVarIO invites_tvar
                  return $ Right [uId],
                _deleteInvites = \_ -> return $ Right (),
                _notifyEmailVerification = \_ _ -> atomically . writeTVar invites_tvar $ Nothing,
                _selectUserByEmail = \_ -> return $ Left D.SelectUserByEmailErrorNotFound,
                _insertInvite = \uId e -> fmap Right . atomically . writeTVar invites_tvar $ Just (uId, e),
                _selectUser = \_ -> return $ Right (D.User (D.UserId 0) "" "" (D.Email "")),
                _notifyInvite = \_ _ -> return (),
                _insertRequest = \sender_id recipient_id -> fmap Right . atomically . writeTVar requests_tvar $ Just (sender_id, recipient_id),
                _notifyNewAccountCreated = \_ _ -> return ()
              }
      runApp
        fixture
        ( do
            _ <- createInvite (D.UserId 1) (D.Email "abc@123.com")
            register accountData
        )
        `shouldReturn` Right ()
      readTVarIO invites_tvar `shouldReturn` Nothing
      readTVarIO requests_tvar `shouldReturn` Just (D.UserId 1, D.UserId 2)

    it "should return failure and not notify any email verification" $ do
      let fixture =
            emptyFixture
              { _insertUser = \_ _ _ _ _ -> return $ Left D.RegistrationErrorEmailTaken,
                _generateSalt = \_ -> return $ D.Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ D.HashedPassword "hashed password"
              }
      runApp fixture (register accountData) `shouldReturn` Left D.RegistrationErrorEmailTaken

  describe "verifyEmail" $ do
    it "should call the correct repo function" $ do
      let fixture =
            emptyFixture
              { _setEmailVerified =
                  \_ vcode ->
                    case vcode of
                      "vCode" -> return $ Right ()
                      _ -> unimplemented
              }
      runApp fixture (verifyEmail email "vCode") `shouldReturn` Right ()
    it "should return the failure if writing to repo fail" $ do
      let fixture =
            emptyFixture
              { _setEmailVerified = \_ _ -> return $ Left D.EmailVerificationErrorInvalidCode
              }
      runApp fixture (verifyEmail email "vCode") `shouldReturn` Left D.EmailVerificationErrorInvalidCode
  describe "login" $ do
    it "should fail if the auth is incorrect" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return Nothing
              }
      runApp fixture (login auth) `shouldReturn` Left D.LoginErrorInvalidEmail
    it "should fail if the email has not been verified" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return $ Just $ currentUser {D.currentUserIsEmailVerified = False},
                _hashPassword = \_ _ -> return hashedPassword
              }
      runApp fixture (login auth) `shouldReturn` Left D.LoginErrorEmailNotVerified
    it "should return a session if the login is successful" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return $ Just currentUser,
                _newSession = \_ -> return $ Just $ D.SessionId "sId",
                _hashPassword = \_ _ -> return hashedPassword
              }
      runApp fixture (login auth) `shouldReturn` Right (currentUser, D.SessionId "sId")

runApp :: Fixture IO -> App a -> IO a
runApp fixture action = do
  runReaderT (unApp action) fixture

data Fixture m = Fixture
  { _insertUser :: D.Email -> D.HashedPassword -> D.Salt -> Text -> Text -> m (Either D.RegistrationError (D.UserId, D.VerificationCode)),
    _setEmailVerified :: D.Email -> D.VerificationCode -> m (Either D.EmailVerificationError ()),
    _getCurrentUser :: D.Email -> m (Maybe D.CurrentUser),
    _deleteAuth :: D.Email -> D.HashedPassword -> m (Either D.AccountDeletionError ()),
    _updatePassword :: D.Email -> D.HashedPassword -> m (Either D.ResetPasswordError ()),
    _notifyEmailVerification :: D.User -> D.VerificationCode -> m (),
    _notifyPasswordReset :: D.Email -> D.ResetToken -> m (),
    _newSession :: D.UserId -> m (Maybe D.SessionId),
    _isSessionValid :: D.SessionId -> m (Maybe D.UserId),
    _deleteSession :: D.SessionId -> m (Either D.LogoutError ()),
    _generateSalt :: Int -> m D.Salt,
    _hashPassword :: D.Password -> D.Salt -> m D.HashedPassword,
    _insertEmail :: D.UserId -> D.Email -> m (Either Text ()),
    _notifyRequest :: D.User -> D.Email -> m (),
    _notifyRequestAccept :: D.User -> D.Email -> m (),
    _notifyInvite :: D.User -> D.Email -> m (),
    _insertInvite :: D.UserId -> D.Email -> m (Either D.CreateInviteError ()),
    _selectInvitesSendersIds :: D.Email -> m (Either Text [D.UserId]),
    _deleteInvites :: D.Email -> m (Either Text ()),
    _insertRequest :: D.UserId -> D.UserId -> m (Either D.CreateRequestError ()),
    _getPendingSentRequests :: D.UserId -> m [D.RequestedUser],
    _getPendingReceivedRequests :: D.UserId -> m [D.RequestingUser],
    _updateRequestAccepted :: D.UserId -> D.UserId -> m (Either Text ()),
    _updateRequestIgnored :: D.UserId -> D.UserId -> m (Either Text ()),
    _selectSentRequest :: D.UserId -> D.UserId -> m (Maybe D.RequestedUser),
    _selectReceivedRequest :: D.UserId -> D.UserId -> m (Maybe D.RequestingUser),
    _getSentRequestsCount :: D.UserId -> m (Either Text Int),
    _getReceivedRequestsCount :: D.UserId -> m (Either Text Int),
    _deleteRequest :: D.UserId -> D.UserId -> m (Either Text ()),
    _selectUserDetails :: D.UserId -> m (Either Text D.UserDetails),
    _updateUserDetails :: D.UserId -> D.UserDetails -> m (Either Text ()),
    _selectUsers :: D.UserId -> Text -> m [D.User],
    _selectDirectoryUsers :: D.UserId -> Text -> m (Either Text [D.DirectoryUser]),
    _selectUser :: D.UserId -> m (Either Text D.User),
    _selectUsersCount :: m (Either Text Int),
    _selectUserByEmail :: D.Email -> m (Either D.SelectUserByEmailError D.User),
    _notifyNewAccountCreated :: Text -> Text -> m ()
  }

emptyFixture :: Fixture m
emptyFixture =
  Fixture
    { _insertUser = const unimplemented,
      _setEmailVerified = const unimplemented,
      _getCurrentUser = const unimplemented,
      _deleteAuth = const unimplemented,
      _updatePassword = const unimplemented,
      _notifyEmailVerification = const unimplemented,
      _notifyPasswordReset = const unimplemented,
      _newSession = const unimplemented,
      _isSessionValid = const unimplemented,
      _deleteSession = const unimplemented,
      _generateSalt = const unimplemented,
      _hashPassword = const unimplemented,
      _insertEmail = const unimplemented,
      _notifyRequest = const unimplemented,
      _notifyRequestAccept = const unimplemented,
      _notifyInvite = const unimplemented,
      _insertInvite = const unimplemented,
      _selectInvitesSendersIds = const unimplemented,
      _deleteInvites = const unimplemented,
      _insertRequest = const unimplemented,
      _getPendingSentRequests = const unimplemented,
      _getPendingReceivedRequests = const unimplemented,
      _updateRequestAccepted = const unimplemented,
      _updateRequestIgnored = const unimplemented,
      _selectSentRequest = const unimplemented,
      _selectReceivedRequest = const unimplemented,
      _getSentRequestsCount = const unimplemented,
      _getReceivedRequestsCount = const unimplemented,
      _deleteRequest = const unimplemented,
      _selectUserDetails = const unimplemented,
      _updateUserDetails = const unimplemented,
      _selectUsers = const unimplemented,
      _selectDirectoryUsers = const unimplemented,
      _selectUser = const unimplemented,
      _selectUsersCount = unimplemented,
      _selectUserByEmail = const unimplemented,
      _notifyNewAccountCreated = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (Fixture IO) IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader (Fixture IO), MonadIO)

instance D.AuthRepo App where
  insertUser = dispatch5 _insertUser
  setEmailVerified = dispatch2 _setEmailVerified
  getCurrentUser = dispatch1 _getCurrentUser
  deleteAuth = dispatch2 _deleteAuth
  updatePassword = dispatch2 _updatePassword

instance D.EmailNotifier App where
  notifyEmailVerification = dispatch2 _notifyEmailVerification
  notifyPasswordReset = dispatch2 _notifyPasswordReset
  notifyRequest = dispatch2 _notifyRequest
  notifyRequestAccept = dispatch2 _notifyRequestAccept
  notifyInvite = dispatch2 _notifyInvite
  notifyNewAccountCreated = dispatch2 _notifyNewAccountCreated

instance D.SessionRepo App where
  newSession = dispatch1 _newSession
  isSessionValid = dispatch1 _isSessionValid
  deleteSession = dispatch1 _deleteSession

instance D.SaltProvider App where
  generateSalt = dispatch1 _generateSalt

instance D.PasswordHasher App where
  hashPassword = dispatch2 _hashPassword

instance D.EmailRepo App where
  insertEmail = dispatch2 _insertEmail

instance D.InviteRepo App where
  insertInvite = dispatch2 _insertInvite
  selectInvitesSendersIds = dispatch1 _selectInvitesSendersIds
  deleteInvites = dispatch1 _deleteInvites

instance D.RequestRepo App where
  insertRequest = dispatch2 _insertRequest
  getPendingSentRequests = dispatch1 _getPendingSentRequests
  getPendingReceivedRequests = dispatch1 _getPendingReceivedRequests
  updateRequestAccepted = dispatch2 _updateRequestAccepted
  updateRequestIgnored = dispatch2 _updateRequestIgnored
  selectSentRequest = dispatch2 _selectSentRequest
  selectReceivedRequest = dispatch2 _selectReceivedRequest
  getSentRequestsCount = dispatch1 _getSentRequestsCount
  getReceivedRequestsCount = dispatch1 _getReceivedRequestsCount
  deleteRequest = dispatch2 _deleteRequest

instance D.UserRepo App where
  selectUserDetails = dispatch1 _selectUserDetails
  updateUserDetails = dispatch2 _updateUserDetails
  selectDirectoryUsers = dispatch2 _selectDirectoryUsers
  selectUser = dispatch1 _selectUser
  selectUsersCount = dispatch0 _selectUsersCount
  selectUserByEmail = dispatch1 _selectUserByEmail
