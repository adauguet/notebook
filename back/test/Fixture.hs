module Fixture where

import ClassyPrelude
import qualified Domain.Types as D
import Text.StringRandom

unimplemented :: a
unimplemented = error "unimplemented"

dispatch0 :: (MonadIO m, MonadReader r m) => (r -> IO b) -> m b
dispatch0 getter = do
  func <- asks getter
  liftIO func

dispatch1 :: (MonadIO m, MonadReader r m) => (r -> a -> IO b) -> (a -> m b)
dispatch1 getter param = do
  func <- asks getter
  liftIO $ func param

dispatch2 :: (MonadIO m, MonadReader r m) => (r -> a -> b -> IO c) -> (a -> b -> m c)
dispatch2 getter param1 param2 = do
  func <- asks getter
  liftIO $ func param1 param2

dispatch3 :: (MonadIO m, MonadReader r m) => (r -> a -> b -> c -> IO d) -> (a -> b -> c -> m d)
dispatch3 getter param1 param2 param3 = do
  func <- asks getter
  liftIO $ func param1 param2 param3

dispatch4 :: (MonadIO m, MonadReader r m) => (r -> a -> b -> c -> d -> IO e) -> (a -> b -> c -> d -> m e)
dispatch4 getter param1 param2 param3 param4 = do
  func <- asks getter
  liftIO $ func param1 param2 param3 param4

dispatch5 :: (MonadIO m, MonadReader r m) => (r -> a -> b -> c -> d -> e -> IO f) -> (a -> b -> c -> d -> e -> m f)
dispatch5 getter param1 param2 param3 param4 param5 = do
  func <- asks getter
  liftIO $ func param1 param2 param3 param4 param5

randomAuth :: IO D.Auth
randomAuth = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  password <- stringRandomIO "[A-Za-z0-9]{20}"
  return $
    either (error . show) id $
      D.Auth <$> D.mkEmail email <*> D.mkPassword password

randomEmail :: IO D.Email
randomEmail = do
  email <- stringRandomIO "[A-Za-z0-9]{16}@test\\.com"
  return $ either (error . show) id $ D.mkEmail email