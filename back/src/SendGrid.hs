module SendGrid where

import ClassyPrelude
import qualified Clay as C
import Clay.Render as C (htmlInline)
import Data.Aeson.Types
import Data.Has
import qualified Domain.Types as D
import Network.Mail.Mime hiding (simpleMail)
import Network.Mail.SMTP (Password, UserName, sendMailWithLogin', simpleMail)
import Network.Socket (HostName, PortNumber)
import Network.URL
import qualified Text.Blaze.Html as H
import Text.Blaze.Html.Renderer.Text
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as HA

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

sendVerificationEmail :: (SG r m) => D.Email -> D.VerificationCode -> m ()
sendVerificationEmail email vCode =
  withConfig $
    \(Config server port_ userName apiKey from baseURL) ->
      let subject = "Vérifier mon adresse email"
          urlString =
            baseURL
              |> (\url -> url {url_path = url_path url <> "account/verify"})
              |> flip add_param ("code", unpack vCode)
              |> flip add_param ("email", unpack $ D.rawEmail email)
              |> exportURL
              |> pack
          body = plainPart $ fromStrict $ "Pour vérifier votre adresse email, merci de cliquer ce lien ou de le copier/coller dans votre navigateur :\n" <> urlString
          html = htmlPart $
            renderHtml $ do
              H.a
                H.! HA.href (H.textValue urlString)
                H.! HA.target "_blank"
                $ H.button
                  H.! HA.style (H.textValue buttonCss)
                  $ "Vérifier mon adresse email"
          mail = simpleMail (fromAddress from) (to email) [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

sendResetPasswordEmail :: (SG r m) => D.Email -> D.ResetToken -> m ()
sendResetPasswordEmail email token =
  withConfig $
    \(Config server port_ userName apiKey from baseURL) ->
      let subject = "Réinitialiser mon mot de passe"
          urlString =
            baseURL
              |> (\url -> url {url_path = url_path url <> "login/reset"})
              |> flip add_param ("token", unpack token)
              |> flip add_param ("email", unpack $ D.rawEmail email)
              |> exportURL
              |> pack
          body = plainPart $ fromStrict $ "Pour réinitialiser votre mot de passe, merci de cliquer sur ce lien ou de le copier/coller dans votre navigateur :\n" <> urlString
          html = htmlPart $
            renderHtml $ do
              H.a
                H.! HA.href (H.textValue urlString)
                H.! HA.target "_blank"
                $ H.button
                  H.! HA.style (H.textValue buttonCss)
                  $ "Réinitialiser mon mot de passe"
          mail = simpleMail (fromAddress from) (to email) [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

sendRequestNotificationEmail :: (SG r m) => D.User -> D.Email -> m ()
sendRequestNotificationEmail (D.User _ firstName lastName _) email =
  withConfig $
    \(Config server port_ userName apiKey from _) ->
      let sender = firstName <> " " <> lastName
          subject = sender <> " souhaite vous ajouter à ses contacts"
          body = plainPart $ fromStrict $ sender <> " souhaite vous ajouter à ses contacts. Pour accepter sa demande, rendez-vous sur CoRépertoire.com !"
          html = htmlPart $
            renderHtml $ do
              H.text $ sender <> " souhaite vous ajouter à ses contacts."
              H.br
              H.text "Pour accepter sa demande, rendez-vous sur CoRépertoire !"
              H.br
              H.br
              H.a
                H.! HA.href (H.textValue "https://corepertoire.com")
                H.! HA.target "_blank"
                $ "corepertoire.com"
          mail = simpleMail (fromAddress from) (to email) [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

sendAcceptRequestNotificationEmail :: (SG r m) => D.User -> D.Email -> m ()
sendAcceptRequestNotificationEmail (D.User _ firstName lastName _) email =
  withConfig $
    \(Config server port_ userName apiKey from _) ->
      let recipient = firstName <> " " <> lastName
          subject = recipient <> " a accepté votre demande."
          body = plainPart $ fromStrict $ recipient <> " a accepté votre demande. Vos coordonnées sont désormais partagées !"
          html = htmlPart $
            renderHtml $ do
              H.text $ recipient <> " a accepté votre demande."
              H.br
              H.text "Vos coordonnées sont désormais partagées !"
              H.br
              H.br
              H.a
                H.! HA.href (H.textValue "https://corepertoire.com")
                H.! HA.target "_blank"
                $ "corepertoire.com"
          mail = simpleMail (fromAddress from) (to email) [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

sendInviteEmail :: (SG r m) => D.User -> D.Email -> m ()
sendInviteEmail (D.User _ firstName lastName _) email =
  withConfig $
    \(Config server port_ userName apiKey from _) ->
      let sender = firstName <> " " <> lastName
          subject = sender <> " vous invite à rejoindre CoRépertoire !"
          body = plainPart $ fromStrict $ sender <> " vous invite à rejoindre CoRépertoire, le carnet d'adresse partagé, sécurisé et toujours à jour. Pour en savoir plus et créer votre compte, rendez-vous sur corepertoire.com."
          html = htmlPart $
            renderHtml $ do
              H.text $ sender <> " vous invite à rejoindre CoRépertoire, le carnet d'adresse partagé, sécurisé et toujours à jour."
              H.br
              H.text "Pour en savoir plus et créer votre compte, rendez-vous sur corepertoire.com."
              H.br
              H.br
              H.a
                H.! HA.href (H.textValue "https://corepertoire.com")
                H.! HA.target "_blank"
                $ "corepertoire.com"
          mail = simpleMail (fromAddress from) (to email) [] [] subject [body, html]
       in sendMailWithLogin' server port_ userName apiKey mail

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

infixl 0 |>

(|>) :: a -> (a -> b) -> b
x |> f = f x

-- Helpers

fromAddress :: From -> Address
fromAddress (From name email) = Address (Just name) email

to :: D.Email -> [Address]
to email = [Address Nothing (D.rawEmail email)]

-- Css

buttonCss :: Text
buttonCss =
  toStrict $
    C.renderWith C.htmlInline [] $ do
      C.boxSizing C.borderBox
      C.borderColor color
      C.fontWeight $ C.weight 400
      C.textDecoration C.none
      C.display C.inlineBlock
      margin (C.px 0)
      C.color C.white
      C.backgroundColor color
      C.border C.solid (C.px 1) color
      borderRadius (C.px 2)
      C.fontSize (C.px 14)
      padding2 (C.px 12) (C.px 45)
  where
    color = C.rgb 52 142 218

margin :: C.Size a -> C.Css
margin size =
  C.margin size size size size

borderRadius :: C.Size a -> C.Css
borderRadius value =
  C.borderRadius value value value value

padding2 :: C.Size a -> C.Size a -> C.Css
padding2 verticalPadding horizontalPadding =
  C.padding verticalPadding horizontalPadding verticalPadding horizontalPadding
