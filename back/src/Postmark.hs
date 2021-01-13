module Postmark where

import ClassyPrelude
import Data.Aeson.Types
import Data.Has
import qualified Domain.Types as D
import Network.HTTP.Client.Conduit hiding (httpNoBody)
import Network.HTTP.Simple
import Network.HTTP.Types.Header

newtype Config = Config {configToken :: Text}
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o -> Config <$> o .: "token"

type PM r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: PM r m => (Config -> IO a) -> m a
withConfig action = do
  config <- asks getter
  liftIO $ action config

sendInviteEmail :: (PM r m) => D.User -> D.Email -> m (Either D.SendInviteEmailError ())
sendInviteEmail (D.User _ firstName lastName _) (D.Email email) = do
  withConfig $
    \(Config token) -> do
      let model = TemplateModel $ firstName <> " " <> lastName
          body = Body "person18@example.com" email 21806555 model
          headers = [(hAccept, "application/json"), ("X-Postmark-Server-Token", encodeUtf8 token)]
          request =
            setRequestBodyJSON body $
              setRequestHeaders headers $
                parseRequest_ "POST https://api.postmarkapp.com/email/withTemplate"
      response <- httpNoBody request
      case getResponseStatusCode response of
        200 ->
          return $ Right ()
        _ ->
          return $ Left D.SendInviteEmailErrorCouldNotSendEmail

data Body = Body
  { from_ :: Text,
    to_ :: Text,
    templateId_ :: Int,
    templateModel_ :: TemplateModel
  }
  deriving (Show, Eq)

instance ToJSON Body where
  toJSON (Body from to templateId templateModel) =
    object
      [ "From" .= from,
        "To" .= to,
        "TemplateId" .= templateId,
        "TemplateModel" .= templateModel
      ]

newtype TemplateModel = TemplateModel {username :: Text}
  deriving (Show, Eq)

instance ToJSON TemplateModel where
  toJSON (TemplateModel userName) = object ["username" .= userName]
