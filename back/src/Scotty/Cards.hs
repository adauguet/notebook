module Scotty.Cards where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Web.Scotty.Trans
import Network.HTTP.Types.Status
import Scotty.Helpers (parse', requestValidSession)

create :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
create = do
  uId <- requestValidSession
  cards <- parse'
  res <- lift $ D.createCards uId cards
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not create cards: " <> show e
      status status500

get :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
get = do
  uId <- requestValidSession
  cId <- D.CardId <$> param "id"
  res <- lift $ D.getCard uId cId
  case res of
    Right card ->
      json card
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not get card: " <> show e
      status status500

update :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
update = do
  uId <- requestValidSession
  cId <- D.CardId <$> param "id"
  card <- parse'
  res <- lift $ D.setCard uId cId card
  case res of
    Right cardId ->
      json cardId
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not update card: " <> show e
      status status500

delete :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
delete = do
  uId <- requestValidSession
  cardId <- D.CardId <$> param "id"
  res <- lift $ D.removeCard uId cardId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not delete card: " <> show e
      status status500