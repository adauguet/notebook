module Fixture where

import ClassyPrelude
import Domain.Types
import Text.StringRandom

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

randomAuth :: IO Auth
randomAuth = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  password <- stringRandomIO "[A-Za-z0-9]{20}"
  return $
    either (error . show) id $
      Auth <$> mkEmail email <*> mkPassword password

randomEmail :: IO Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ mkEmail email