module Domain.ServiceSpec where

import ClassyPrelude
import Domain.Service
import Domain.Types hiding (AuthService (..))
import Fixture
import Test.Hspec

spec :: Spec
spec = do
  let email = either (error . show) id $ mkEmail "abc@123.com"
      password = either (error . show) id $ mkPassword "abcDEF123abcDEF123abcDEF123"
      firstName = "Antoine"
      lastName = "DAUGUET"
      hashedPassword = HashedPassword $ encodeUtf8 "password"
      salt = Salt $ encodeUtf8 "salt"
      accountData = AccountData email password firstName lastName
      auth = Auth email password
      currentUser = CurrentUser (UserId 1) firstName lastName email hashedPassword salt "vCode" True
  describe "register" $ do
    it "should notify email verification upon successful registration" $ do
      tvar <- newTVarIO Nothing
      let fixture =
            emptyFixture
              { _insertUser = \_ _ _ _ _ -> return $ Right "vcode",
                _notifyEmailVerification = \e vCode -> atomically . writeTVar tvar $ Just (e, vCode),
                _generateSalt = \_ -> return $ Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ HashedPassword "hashed password"
              }
      runApp fixture (register accountData) `shouldReturn` Right ()
      readTVarIO tvar `shouldReturn` Just (email, "vcode")
    it "should return failure and not notify any email verification" $ do
      let fixture =
            emptyFixture
              { _insertUser = \_ _ _ _ _ -> return $ Left RegistrationErrorEmailTaken,
                _generateSalt = \_ -> return $ Salt $ fromString "salt",
                _hashPassword = \_ _ -> return $ HashedPassword "hashed password"
              }
      runApp fixture (register accountData) `shouldReturn` Left RegistrationErrorEmailTaken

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
              { _setEmailVerified = \_ _ -> return $ Left EmailVerificationErrorInvalidCode
              }
      runApp fixture (verifyEmail email "vCode") `shouldReturn` Left EmailVerificationErrorInvalidCode
  describe "login" $ do
    it "should fail if the auth is incorrect" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return Nothing
              }
      runApp fixture (login auth) `shouldReturn` Left LoginErrorInvalidAuth
    it "should fail if the email has not been verified" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return $ Just $ currentUser {currentUserIsEmailVerified = False},
                _hashPassword = \_ _ -> return hashedPassword
              }
      runApp fixture (login auth) `shouldReturn` Left LoginErrorEmailNotVerified
    it "should return a session if the login is successful" $ do
      let fixture =
            emptyFixture
              { _getCurrentUser = \_ -> return $ Just currentUser,
                _newSession = \_ -> return $ Just $ SessionId "sId",
                _hashPassword = \_ _ -> return hashedPassword
              }
      runApp fixture (login auth) `shouldReturn` Right (currentUser, SessionId "sId")

runApp :: Fixture IO -> App a -> IO a
runApp fixture action = do
  runReaderT (unApp action) fixture

data Fixture m = Fixture
  { _insertUser :: Email -> HashedPassword -> Salt -> Text -> Text -> m (Either RegistrationError VerificationCode),
    _setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ()),
    _getCurrentUser :: Email -> m (Maybe CurrentUser),
    _deleteAuth :: Email -> HashedPassword -> m (Either AccountDeletionError ()),
    _updatePassword :: Email -> HashedPassword -> m (Either ResetPasswordError ()),
    _notifyEmailVerification :: Email -> VerificationCode -> m (),
    _notifyPasswordReset :: Email -> ResetToken -> m (),
    _newSession :: CurrentUser -> m (Maybe SessionId),
    _isSessionValid :: UserId -> SessionId -> m (Maybe User),
    _deleteSession :: UserId -> m (Either LogoutError ()),
    _generateSalt :: Int -> m Salt,
    _hashPassword :: Password -> Salt -> m HashedPassword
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
      _hashPassword = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (Fixture IO) IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader (Fixture IO), MonadIO)

instance AuthRepo App where
  insertUser = dispatch5 _insertUser
  setEmailVerified = dispatch2 _setEmailVerified
  getCurrentUser = dispatch1 _getCurrentUser
  deleteAuth = dispatch2 _deleteAuth
  updatePassword = dispatch2 _updatePassword

instance EmailNotifier App where
  notifyEmailVerification = dispatch2 _notifyEmailVerification
  notifyPasswordReset = dispatch2 _notifyPasswordReset

instance SessionRepo App where
  newSession = dispatch1 _newSession
  isSessionValid = dispatch2 _isSessionValid
  deleteSession = dispatch1 _deleteSession

instance SaltProvider App where
  generateSalt = dispatch1 _generateSalt

instance PasswordHasher App where
  hashPassword = dispatch2 _hashPassword