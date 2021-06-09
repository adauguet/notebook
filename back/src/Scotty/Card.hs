module Scotty.Card where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Web.Scotty.Trans
import Network.HTTP.Types.Status
import Scotty.Helpers (parse', requestValidSession)

create :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
create = do
  uId <- requestValidSession
  cardData <- parse'
  res <- lift $ D.createCard uId cardData
  case res of
    Right cardId -> do
      json cardId
    Left e -> do
      lift $ logLocM WarningS $ ls $ "Could not create cards: " <> show e
      status status500
