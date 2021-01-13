module Scotty.Invite where

import ClassyPrelude
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

create :: (AuthService m, KatipContext m) => ActionT LText m ()
create = do
  uId <- requestValidSession
  email <- parse'

  res <- lift $ createInvite uId email
  case res of
    Right _ ->
      status status200
    Left CreateInviteErrorUserAlreadyExists -> do
      lift $ logLocM WarningS "could not create invite, user already exists"
      status status403
    Left (CreateInviteErrorCouldNotSelectUserByEmail e) -> do
      lift $ logLocM WarningS $ ls $ "could not select user by email: " <> e
      status status500
    Left (CreateInviteErrorCountNotSelectUser e) -> do
      lift $ logLocM WarningS $ ls $ "could not select user: " <> e
      status status500
    Left (CreateInviteErrorCouldNotCreateInvite e) -> do
      lift $ logLocM WarningS $ ls $ tshow e
      status status500
    Left (CreateInviteErrorCouldNotSendEmail _) -> do
      lift $ logLocM WarningS "could not send invite email"
      status status500