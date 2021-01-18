module Postmark where

import ClassyPrelude
import Data.Aeson.QQ
import Data.Aeson.Types
import Data.Has
import qualified Domain.Types as D
import Katip
import Network.HTTP.Client.Conduit hiding (httpNoBody)
import Network.HTTP.Simple
import Network.HTTP.Types.Header
import Network.URL

data Config = Config
  { configFrom :: D.Email,
    configToken :: Text,
    configBaseURL :: URL,
    configTemplatesURL :: String
  }
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = withObject "Config" $ \o -> do
    Config
      <$> o .: "from"
      <*> o .: "token"
      <*> (o .: "base_url" >>= parseURL)
      <*> o .: "templates_url"

parseURL :: String -> Parser URL
parseURL string = case importURL string of
  Just url ->
    return url
  Nothing ->
    parseFail "could not parse URL"

type PM r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: PM r m => (Config -> m a) -> m a
withConfig action = do
  config <- asks getter
  action config

sendInvite :: (PM r m, KatipContext m) => D.User -> D.Email -> m ()
sendInvite (D.User _ firstName lastName _) (D.Email email) = do
  withConfig $
    \(Config from token baseURL templatesURL) -> do
      let headers =
            [ (hAccept, "application/json"),
              ("X-Postmark-Server-Token", encodeUtf8 token)
            ]
          request =
            setRequestBodyJSON
              [aesonQQ| {
                From: #{from},
                To: #{email},
                TemplateId: 21806555,
                TemplateModel: {
                  username: #{firstName <> " " <> lastName},
                  create_account_url: #{exportURL baseURL}
                }
              } |]
              $ setRequestHeaders headers $
                parseRequest_ $ "POST " <> templatesURL
      response <- httpBS request
      logLocM WarningS $ ls $ exportURL baseURL
      case getResponseStatusCode response of
        200 ->
          return ()
        _ -> do
          logLocM WarningS $ ls $ getResponseBody response
          return ()

sendEmailVerification :: (PM r m, KatipContext m) => D.User -> D.VerificationCode -> m ()
sendEmailVerification (D.User _ firstName _ (D.Email email)) vCode = do
  withConfig $
    \(Config from token baseURL templatesURL) -> do
      let confirmEmailURL =
            exportURL $
              flip add_param ("email", unpack email) $
                flip add_param ("code", unpack vCode) $
                  (\url -> url {url_path = url_path url <> "account/verify"})
                    baseURL
          headers =
            [ (hAccept, "application/json"),
              ("X-Postmark-Server-Token", encodeUtf8 token)
            ]
          request =
            setRequestBodyJSON
              [aesonQQ| {
                From: #{from},
                To: #{email},
                TemplateId: 21867244,
                TemplateModel: {
                  user_first_name: #{firstName},
                  confirm_email_url: #{confirmEmailURL}
                }
              } |]
              $ setRequestHeaders headers $
                parseRequest_ $ "POST " <> templatesURL
      response <- httpBS request
      case getResponseStatusCode response of
        200 ->
          return ()
        _ -> do
          logLocM WarningS $ ls $ getResponseBody response
          return ()
