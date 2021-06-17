module Scotty.Form where

import ClassyPrelude
import Data.UUID
import qualified Domain.Types as D
import Katip
import Network.HTTP.Types.Status
import Scotty.Helpers (requestValidSession, parse')
import Web.Scotty.Trans

fetchAll :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
fetchAll = do
  uId <- requestValidSession
  res <- lift $ D.getForms uId
  case res of
    Right forms ->
      json forms
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not get forms: " <> show e
      status status500

create :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
create = do
  uId <- requestValidSession
  formData <- parse'
  res <- lift $ D.createForm uId formData
  case res of
    Right form ->
      json form
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not create form: " <> show e
      status status500

get :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
get = do
  fId <- D.FormId <$> param "id"
  res <- lift $ D.getForm fId
  case res of
    Right form ->
      json form
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not get form: " <> show e
      status status500

put :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
put = do
  uId <- requestValidSession
  fId <- D.FormId <$> param "id"
  formData <- parse'
  res <- lift $ D.putForm uId fId formData
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not put form: " <> show e
      status status500

delete :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
delete = do
  uId <- requestValidSession
  fId <- D.FormId <$> param "id"
  res <- lift $ D.removeForm uId fId
  case res of
    Right _ ->
      status status200
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not delete form: " <> show e
      status status500

getByUUID :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getByUUID = do
  mUUID <- fromText <$> param "uuid"
  case mUUID of
    Just uuid -> do
      res <- lift $ D.getFormByUUID uuid
      case res of
        Right form ->
          json form
        Left e -> do
          lift $ logLocM WarningS $ ls $ "could not get form: " <> show e
          status status500
    Nothing -> do
      lift $ logLocM WarningS "could not retrieve uuid param"
      status status400

postAnswers :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
postAnswers = do
  mUUID <- fromText <$> param "uuid"
  case mUUID of
    Just uuid -> do
      answers <- parse'
      res <- lift $ D.postFormAnswer uuid answers
      case res of
        Right _ ->
          status status200
        Left e -> do
          lift $ logLocM WarningS $ ls $ "could not port form answer: " <> show e
          status status500
    Nothing -> do
      lift $ logLocM WarningS "could not retrieve uuid param"
      status status400

getAnswers :: (MonadIO m, D.AuthService m, KatipContext m) => ActionT LText m ()
getAnswers = do
  uId <- requestValidSession
  fId <- D.FormId <$> param "id"
  res <- lift $ D.getFormAnswers uId fId
  case res of
    Right answers ->
      json answers
    Left e -> do
      lift $ logLocM WarningS $ ls $ "could not get form answers: " <> show e
      status status500