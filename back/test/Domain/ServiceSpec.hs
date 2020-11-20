module Domain.ServiceSpec where

import ClassyPrelude
import Domain.Service
import Domain.Types hiding (AuthService (..))
import Fixture
import Test.Hspec

spec :: Spec
spec = do
  let auth = either (error . show) id $ Auth <$> mkEmail "abc@123.com" <*> mkPassword "abcDEF123abcDEF123abcDEF123"
      user = CurrentUser "Antoine" "DAUGUET"
  describe "register" $ do
    it "should notify email verification upon successful registration" $ do
      tvar <- newTVarIO Nothing
      let fixture =
            emptyFixture
              { _insertUser = \_ _ -> return $ Right "vcode",
                _notifyEmailVerification = \email vCode -> atomically . writeTVar tvar $ Just (email, vCode)
              }
      runApp fixture (register auth user) `shouldReturn` Right ()
      readTVarIO tvar `shouldReturn` Just (authEmail auth, "vcode")
    it "should return failure and not notify any email verification" $ do
      let fixture =
            emptyFixture
              { _insertUser = \_ _ -> return $ Left RegistrationErrorEmailTaken
              }
      runApp fixture (register auth user) `shouldReturn` Left RegistrationErrorEmailTaken

  describe "verifyEmail" $ do
    it "should call the correct repo function" $ do
      let fixture =
            emptyFixture
              { _setEmailVerified =
                  \_ vcode -> case vcode of
                    "vCode" -> return $ Right ()
                    _ -> unimplemented
              }
      email <- randomEmail
      runApp fixture (verifyEmail email "vCode") `shouldReturn` Right ()
    it "should return the failure if writing to repo fail" $ do
      let fixture =
            emptyFixture
              { _setEmailVerified = \_ _ -> return $ Left EmailVerificationErrorInvalidCode
              }
      email <- randomEmail
      runApp fixture (verifyEmail email "vCode") `shouldReturn` Left EmailVerificationErrorInvalidCode
  describe "login" $ do
    it "should fail if the auth is incorrect" $ do
      let fixture =
            emptyFixture
              { _getUserByAuth = \_ -> return Nothing
              }
      runApp fixture (login auth) `shouldReturn` Left LoginErrorInvalidAuth
    it "should fail if the email has not been verified" $ do
      let fixture =
            emptyFixture
              { _getUserByAuth = \_ -> return $ Just (CurrentUserId 1, user, False)
              }
      runApp fixture (login auth) `shouldReturn` Left LoginErrorEmailNotVerified
    it "should return a session if the login is successful" $ do
      let fixture =
            emptyFixture
              { _getUserByAuth = \_ -> return $ Just (CurrentUserId 1, user, True),
                _newSession = \_ _ -> return $ Just (SessionId "sId")
              }
      runApp fixture (login auth) `shouldReturn` Right (CurrentUserId 1, CurrentUser "Antoine" "DAUGUET", SessionId "sId")

runApp :: Fixture IO -> App a -> IO a
runApp fixture action = do
  runReaderT (unApp action) fixture

data Fixture m = Fixture
  { _insertUser :: Auth -> CurrentUser -> m (Either RegistrationError VerificationCode),
    _setEmailVerified :: Email -> VerificationCode -> m (Either EmailVerificationError ()),
    _getUserByAuth :: Auth -> m (Maybe (CurrentUserId, CurrentUser, Bool)),
    _deleteAuth :: Auth -> m (Either AccountDeletionError ()),
    _updatePassword :: Email -> Password -> m (Either ResetPasswordError ()),
    _notifyEmailVerification :: Email -> VerificationCode -> m (),
    _notifyPasswordReset :: Email -> ResetToken -> m (),
    _newSession :: CurrentUserId -> CurrentUser -> m (Maybe SessionId),
    _isSessionValid :: CurrentUserId -> SessionId -> m (Maybe CurrentUser),
    _deleteSession :: CurrentUserId -> m (Either LogoutError ())
  }

emptyFixture :: Fixture m
emptyFixture =
  Fixture
    { _insertUser = const unimplemented,
      _setEmailVerified = const unimplemented,
      _getUserByAuth = const unimplemented,
      _deleteAuth = const unimplemented,
      _updatePassword = const unimplemented,
      _notifyEmailVerification = const unimplemented,
      _notifyPasswordReset = const unimplemented,
      _newSession = const unimplemented,
      _isSessionValid = const unimplemented,
      _deleteSession = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (Fixture IO) IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader (Fixture IO), MonadIO)

instance AuthRepo App where
  insertUser = dispatch2 _insertUser
  setEmailVerified = dispatch2 _setEmailVerified
  getUserByAuth = dispatch1 _getUserByAuth
  deleteAuth = dispatch1 _deleteAuth
  updatePassword = dispatch2 _updatePassword

instance EmailNotifier App where
  notifyEmailVerification = dispatch2 _notifyEmailVerification
  notifyPasswordReset = dispatch2 _notifyPasswordReset

instance SessionRepo App where
  newSession = dispatch2 _newSession
  isSessionValid = dispatch2 _isSessionValid
  deleteSession = dispatch1 _deleteSession