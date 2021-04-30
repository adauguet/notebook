module Scotty.User where

import ClassyPrelude
import Codec.Picture
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Config
import Scotty.Helpers
import Web.Scotty.Trans

getUserDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getUserDetails = do
  uId <- requestValidSession
  res <- lift $ D.getUserDetails uId
  case res of
    Left _ -> do
      lift $ logLocM InfoS "Could not get user"
      status status404
    Right user -> do
      status status200
      json user

putUserDetails :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
putUserDetails = do
  uId <- requestValidSession
  details <- parse'
  res <- lift $ D.setUserDetails uId details
  case res of
    Left err ->
      lift $ logLocM WarningS $ "Could not update user: " <> ls err
    Right _ ->
      status status200

search :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search = do
  currentUserId <- requestValidSession
  query <- param "query"
  res <- lift $ D.searchDirectory currentUserId query
  case res of
    Left t ->
      lift $ logLocM WarningS $ ls $ "could not search for users: " <> t
    Right users ->
      json users

search2 :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
search2 = do
  currentUserId <- requestValidSession
  query <- param "query"
  res <- lift $ D.searchDirectory2 currentUserId query
  case res of
    Left t ->
      lift $ logLocM WarningS $ ls $ "could not search for users: " <> t
    Right users ->
      json users

fetch :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetch = do
  currentUserId <- requestValidSession
  userId <- param "id"
  res <- lift $ D.fetchPerson currentUserId (D.UserId userId)
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status status500
    Right person -> do
      status status200
      json person

getCounters :: (D.AuthService m, KatipContext m) => ActionT LText m ()
getCounters = do
  currentUserId <- requestValidSession
  res <- lift $ D.getCounters currentUserId
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status status500
    Right counters -> do
      status status200
      json counters

count :: (D.AuthService m, KatipContext m) => ActionT LText m ()
count = do
  _ <- requestValidSession
  res <- lift D.getUsersCount
  case res of
    Left err -> do
      lift $ logLocM WarningS $ ls err
      status status500
    Right c -> do
      json c
      status status200

cap :: Int -> IO ByteString -> IO (Either D.UploadAvatarErrors ByteString)
cap max_ reader =
  let step acc = do
        chunk <- reader
        if not (null chunk)
          then
            let new = acc <> chunk
             in if length new <= max_
                  then step new
                  else return $ Left D.FileTooBig
          else return $ Right acc
   in step mempty

postAvatar :: (D.AuthService m, KatipContext m) => Config -> ActionT LText m ()
postAvatar (Config _ _ _ maxSize) = do
  uId <- requestValidSession
  reader <- bodyReader
  res <- liftIO $ cap maxSize reader
  case res of
    Left err -> do
      json $ show err
      status status500
    Right bs -> do
      case decodeImage bs of
        Left err -> do
          json err
          status status500
        Right image -> do
          case encodeDynamicPng image of
            Left err -> do
              json err
              status status500
            Right encoded -> do
              res2 <- lift $ D.setAvatar uId encoded
              case res2 of
                Left err -> do
                  json err
                  status status500
                Right _ ->
                  status status200
