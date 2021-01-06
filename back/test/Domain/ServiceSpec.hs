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
  describe "register" $ do
    it "should notify email verification upon successful registration" $ do
      tvar <- newTVarIO Nothing
      let fixture =
            emptyFixture
              { _insertUser = \_ _ _ _ _ -> return $ Right (D.UserId 1, "vcode"),
                _notifyEmailVerification = \e vCode -> atomically . writeTVar tvar $ Just (e, vCode),
                _generateSalt = \_ -> return $ D.Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ D.HashedPassword "hashed password",
                _insertEmail = \_ _ -> return $ Right ()
              }
      runApp fixture (register accountData) `shouldReturn` Right ()
      readTVarIO tvar `shouldReturn` Just (email, "vcode")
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
    _notifyEmailVerification :: D.Email -> D.VerificationCode -> m (),
    _notifyPasswordReset :: D.Email -> D.ResetToken -> m (),
    _newSession :: D.UserId -> m (Maybe D.SessionId),
    _isSessionValid :: D.SessionId -> m (Maybe D.UserId),
    _deleteSession :: D.SessionId -> m (Either D.LogoutError ()),
    _generateSalt :: Int -> m D.Salt,
    _hashPassword :: D.Password -> D.Salt -> m D.HashedPassword,
    _insertEmail :: D.UserId -> D.Email -> m (Either Text ()),
    _notifyRequest :: D.User -> D.Email -> m (),
    _notifyRequestAccept :: D.User -> D.Email -> m ()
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
      _notifyRequestAccept = const unimplemented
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
