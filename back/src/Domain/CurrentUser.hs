module Domain.CurrentUser where

import ClassyPrelude
import Database.PostgreSQL.Simple.FromRow
import Domain.Auth
import Domain.VerificationCode
import Domain.CurrentUserId

data CurrentUser = CurrentUser
  { currentUserId :: CurrentUserId,
    currentUserPrefix :: Maybe Text,
    currentUserGivenName :: Text,
    currentUserMiddleName :: Maybe Text,
    currentUserFamilyName :: Text,
    currentUserPreviousFamilyName :: Maybe Text,
    currentUserSuffix :: Maybe Text,
    currentUserAvatarURL :: Maybe Text,
    currentUserEmail :: Email,
    currentUserHashedPassword :: HashedPassword,
    currentUserSalt :: Salt,
    currentUserVerificationCode :: VerificationCode,
    currentUserIsEmailVerified :: Bool
  }
  deriving (Show, Eq, Generic)

instance FromRow CurrentUser where
  fromRow =
    CurrentUser
      <$> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field
      <*> field

currentUserFullName :: CurrentUser -> Text
currentUserFullName (CurrentUser _ prefix givenName middleName familyName _ suffix _ _ _ _ _ _) =
  unwords $ filter (/= "") $ catMaybes [prefix, Just givenName, middleName, Just familyName, suffix]