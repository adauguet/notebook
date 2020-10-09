{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}

module Lib (someFunc) where

import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import HTTP
import qualified Postgresql as PG

newtype App a = App {unApp :: ReaderT Connection IO a}
  deriving (Applicative, Functor, Monad, MonadReader Connection, MonadIO)

instance D.AuthService App where
  register = PG.register

someFunc :: IO ()
someFunc =
  PG.withState $ \connection -> do
    let runner = flip runReaderT connection . unApp
    HTTP.main 3000 runner