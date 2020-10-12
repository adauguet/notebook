{-# LANGUAGE GeneralizedNewtypeDeriving #-}
{-# LANGUAGE OverloadedStrings #-}

module Lib (someFunc) where

import API
import ClassyPrelude
import Database.PostgreSQL.Simple
import qualified Domain.Auth as D
import qualified PostgreSQL as PG

newtype App a = App {unApp :: ReaderT Connection IO a}
  deriving (Applicative, Functor, Monad, MonadReader Connection, MonadIO)

instance D.AuthService App where
  register = PG.register

someFunc :: IO ()
someFunc =
  PG.withState $ \connection -> do
    let runner = flip runReaderT connection . unApp
    API.main 3000 runner