module Scotty.CurrentUser where

import ClassyPrelude
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers
import Web.Scotty.Trans

getDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getDetails = do
  currentUserId <- requestValidSession
  res <- lift $ D.getCurrentUserDetails currentUserId
  case res of
    Left _ -> do
      lift $ logLocM InfoS "Could not get user"
      status status404
    Right user -> do
      status status200
      json user

putDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
putDetails = do
  uId <- requestValidSession
  details <- parse'
  res <- lift $ D.setCurrentUserDetails uId details
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update user: " <> ls err
    Right _ ->
      status status200

getCounters :: (D.AuthService m, KatipContext m) => ActionT LText m ()
getCounters = do
  currentUserId <- requestValidSession
  res <- lift $ D.getCurrentUserCounters currentUserId
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status status500
    Right counters -> do
      status status200
      json counters

putName :: (D.AuthService m, KatipContext m) => ActionT LText m ()
putName = do
  currentUserId <- requestValidSession
  name <- parse'
  res <- lift $ D.setCurrentUserName currentUserId name
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update current user name: " <> ls err
    Right _ ->
      status status200

putPhones :: (D.AuthService m, KatipContext m) => ActionT LText m ()
putPhones = do
  currentUserId <- requestValidSession
  phoneNumbers <- parse'
  res <- lift $ D.setCurrentUserPhoneNumbers currentUserId phoneNumbers
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update current user phone numbers: " <> ls err
    Right _ ->
      status status200


putEmails :: (D.AuthService m, KatipContext m) => ActionT LText m ()
putEmails = do
  currentUserId <- requestValidSession
  emails <- parse'
  res <- lift $ D.setCurrentUserEmails currentUserId emails
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update current user emails: " <> ls err
    Right _ ->
      status status200


putAddresses :: (D.AuthService m, KatipContext m) => ActionT LText m ()
putAddresses = do
  currentUserId <- requestValidSession
  addresses <- parse'
  res <- lift $ D.setCurrentUserAddresses currentUserId addresses
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update current user addresses: " <> ls err
    Right _ ->
      status status200

completeOnboarding :: (D.AuthService m, KatipContext m) => ActionT LText m ()
completeOnboarding = do
  currentUserId <- requestValidSession
  result <- lift $ D.completeOnboarding currentUserId
  case result of
    Left err ->
      lift $ logLocM WarningS $ "Could not complete onboarding: " <> ls err
    Right _ ->
      status status200