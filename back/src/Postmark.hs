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

headers :: Text -> [(HeaderName, ByteString)]
headers token =
  [ (hAccept, "application/json"),
    ("X-Postmark-Server-Token", encodeUtf8 token)
  ]

send :: (PM r m, KatipContext m) => (URL -> D.Email -> Value) -> m ()
send value =
  withConfig $
    \(Config from token baseURL templatesURL) -> do
      let request =
            setRequestBodyJSON (value baseURL from) $
              setRequestHeaders (headers token) $
                parseRequest_ $ "POST " <> templatesURL
      response <- httpBS request
      logLocM WarningS $ ls $ exportURL baseURL
      case getResponseStatusCode response of
        200 ->
          return ()
        _ -> do
          logLocM WarningS $ ls $ getResponseBody response
          return ()

sendInvite :: (PM r m, KatipContext m) => D.User -> D.Email -> m ()
sendInvite (D.User _ firstName lastName _) (D.Email email) =
  send $
    \baseURL from ->
      [aesonQQ| {
        From: #{from},
        To: #{email},
        TemplateId: 21806555,
        TemplateModel: {
          username: #{firstName <> " " <> lastName},
          create_account_url: #{exportURL baseURL}
        }
      } |]

sendEmailVerification :: (PM r m, KatipContext m) => D.User -> D.VerificationCode -> m ()
sendEmailVerification (D.User _ firstName _ (D.Email email)) vCode =
  send $
    \baseURL from ->
      let confirmEmailURL =
            exportURL $
              flip add_param ("email", unpack email) $
                flip add_param ("code", unpack vCode) $
                  (\url -> url {url_path = url_path url <> "account/verify"})
                    baseURL
       in [aesonQQ| {
            From: #{from},
            To: #{email},
            TemplateId: 21867244,
            TemplateModel: {
              user_first_name: #{firstName},
              confirm_email_url: #{confirmEmailURL}
            }
          } |]

sendResetPasswordEmail :: (PM r m, KatipContext m) => D.User -> D.ResetToken -> m ()
sendResetPasswordEmail (D.User _ firstName _ (D.Email email)) resetToken =
  send $
    \baseURL from ->
      let resetPasswordURL =
            exportURL $
              flip add_param ("email", unpack email) $
                flip add_param ("token", unpack resetToken) $
                  (\url -> url {url_path = url_path url <> "login/reset"})
                    baseURL
       in [aesonQQ| {
            From: #{from},
            To: #{email},
            TemplateId: 21893039,
            TemplateModel: {
              user_first_name: #{firstName},
              reset_password_url: #{resetPasswordURL}
            }
          } |]

sendRequestNotificationEmail :: (PM r m, KatipContext m) => D.User -> D.User -> m ()
sendRequestNotificationEmail (D.User _ senderFirstName senderLastName _) (D.User _ recipientFirstName _ recipientEmail) =
  send $
    \baseURL from ->
      [aesonQQ| {
        From: #{from},
        To: #{recipientEmail},
        TemplateId: 21894143,
        TemplateModel: {
          recipient_first_name: #{recipientFirstName},
          sender_name: #{senderFirstName <> " " <> senderLastName},
          base_url: #{exportURL baseURL}
        }
      } |]

sendAcceptRequestNotificationEmail :: (PM r m, KatipContext m) => D.User -> D.User -> m ()
sendAcceptRequestNotificationEmail (D.User _ senderFirstName _ senderEmail) (D.User _ recipientFirstName recipientLastName _) =
  send $ \baseURL from ->
    [aesonQQ| {
      From: #{from},
      To: #{senderEmail},
      TemplateId: 21894148,
      TemplateModel: {
        sender_first_name: #{senderFirstName},
        recipient_name: #{recipientFirstName <> " " <> recipientLastName},
        base_url: #{exportURL baseURL}
      }
    } |]
