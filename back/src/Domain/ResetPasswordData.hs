module Domain.ResetPasswordData where

import ClassyPrelude
import Data.Aeson
import Domain.Auth

type ResetToken = Text

data ResetPasswordData = ResetPasswordData
  { resetPasswordDataEmail :: Email,
    resetPasswordDataPassword :: Password,
    resetPasswordDataToken :: ResetToken
  }
  deriving (Generic)

instance FromJSON ResetPasswordData where
  parseJSON = withObject "ResetPasswordData" $ \v ->
    ResetPasswordData
      <$> v .: "email"
      <*> v .: "password"
      <*> v .: "token"