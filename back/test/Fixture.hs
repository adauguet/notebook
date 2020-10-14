module Fixture where

import API
import ClassyPrelude
import Domain.Auth
import Network.Wai

data Fixture m = Fixture
  { _register :: Auth -> m (Either RegistrationError ()),
    _verifyEmail :: Email -> VerificationCode -> m (Either EmailVerificationError ())
  }

emptyFixture :: Fixture IO
emptyFixture =
  Fixture
    { _register = const unimplemented,
      _verifyEmail = const unimplemented
    }

newtype App a = App
  { unApp :: ReaderT (Fixture IO) IO a
  }
  deriving (Applicative, Functor, Monad, MonadReader (Fixture IO), MonadIO)

app :: Fixture IO -> IO Application
app fixture = do
  let runner = flip runReaderT fixture . unApp
  API.app runner

instance AuthService App where
  register = dispatch _register
  verifyEmail = dispatch2 _verifyEmail

unimplemented :: a
unimplemented = error "unimplemented"

dispatch :: (MonadIO m, MonadReader r m) => (r -> a -> IO b) -> (a -> m b)
dispatch getter param = do
  func <- asks getter
  liftIO $ func param

dispatch2 :: (MonadIO m, MonadReader r m) => (r -> a -> b -> IO c) -> (a -> b -> m c)
dispatch2 getter param1 param2 = do
  func <- asks getter
  liftIO $ func param1 param2
