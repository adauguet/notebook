module SMTP where

import ClassyPrelude
import Data.Aeson.Types
import Data.Has
import qualified Domain.Types as D
import Network.Mail.Mime hiding (simpleMail)
import Network.Mail.SMTP (Password, UserName, sendMailWithLogin', simpleMail)
import Network.Socket (HostName, PortNumber)
import Network.URL
import qualified Text.Blaze.Html as H
import Text.Blaze.Html.Renderer.Text

data Config = Config
  { configServer :: HostName,
    configPort :: PortNumber,
    configUsername :: UserName,
    configApiKey :: Password,
    configFrom :: From,
    configBaseURL :: URL
  }
  deriving (Generic, Show)

data From = From
  { fromName :: Text,
    fromEmail :: Text
  }
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o -> do
    Config
      <$> o .: "server"
      <*> (fromInteger <$> o .: "port")
      <*> o .: "username"
      <*> o .: "api_key"
      <*> o .: "from"
      <*> (o .: "base_url" >>= parseURL)

parseURL :: String -> Parser URL
parseURL string = case importURL string of
  Just url ->
    return url
  Nothing ->
    parseFail "could not parse URL"

instance FromJSON From where
  parseJSON = withObject "From" $ \o ->
    From
      <$> o .: "name"
      <*> o .: "email"

type SG r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: SG r m => (Config -> IO a) -> m a
withConfig action = do
  config <- asks getter
  liftIO $ action config

sendNewAccountCreated :: (SG r m) => Text -> Text -> m ()
sendNewAccountCreated firstName lastName =
  withConfig $
    \(Config server port_ userName apiKey from _) ->
      let user = firstName <> " " <> lastName
          subject = user <> " a créé son compte sur CoRépertoire"
          body = plainPart $ fromStrict $ user <> " a créé son compte sur CoRépertoire."
          html = htmlPart $
            renderHtml $ do
              H.text $ user <> " a créé son compte sur CoRépertoire."
          mail = simpleMail (fromAddress from) [Address Nothing "person19@example.com"] [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

-- Helpers

fromAddress :: From -> Address
fromAddress (From name email) = Address (Just name) email

toAddress :: D.Email -> [Address]
toAddress email = [Address Nothing (D.rawEmail email)]