module SMTP where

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
          mail = simpleMail (fromAddress from) (toAddress email) [] [] subject [body, html]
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
          mail = simpleMail (fromAddress from) (toAddress email) [] [] subject [body, html]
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
          mail = simpleMail (fromAddress from) (toAddress email) [] [] subject [body, html]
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
          mail = simpleMail (fromAddress from) (toAddress email) [] [] subject [body, html]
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
              H.div
                H.! style
                  ( do
                      C.display C.displayTable
                      C.backgroundColor $ C.rgb 229 231 235
                      C.width $ C.pct 100
                      C.height $ C.pct 100
                  )
                $ H.div
                  H.! style
                    ( do
                        C.display C.tableCell
                        C.verticalAlign C.middle
                        C.marginTop $ C.px 50
                    )
                  $ H.div
                    H.! style
                      ( do
                          C.backgroundColor C.white
                          C.color $ C.rgb 51 50 49
                          C.fontSize $ C.px 18
                          C.lineHeight $ C.px 24
                          C.fontFamily ["Roboto"] [C.sansSerif]
                          C.padding (C.px 50) (C.px 50) (C.px 50) (C.px 50)
                          C.maxWidth $ C.px 500
                          C.marginLeft C.auto
                          C.marginRight C.auto
                          C.marginTop $ C.px 20
                          C.marginBottom $ C.px 20
                      )
                    $ do
                      H.div
                        H.! style
                          ( do
                              C.fontWeight C.bold
                              C.fontSize $ C.px 24
                              C.fontFamily ["Montserrat"] [C.sansSerif]
                          )
                        $ do
                          H.span H.! style (C.color $ C.rgb 235 76 99) $ "Co"
                          H.span H.! style (C.color $ C.rgb 85 191 209) $ "Répertoire"
                      H.div H.! style (C.marginTop $ C.px 40) $ "Bonjour ! 👋"
                      H.div H.! style (C.marginTop $ C.px 20) $ do
                        H.span H.! style (C.fontWeight C.bold) $ H.text sender
                        " vous invite à rejoindre CoRépertoire !"
                      H.div H.! style (C.marginTop $ C.px 20) $ do
                        "CoRépertoire est un répertoire "
                        H.span H.! style (C.fontWeight C.bold) $ "en réseau"
                        ", "
                        H.span H.! style (C.fontWeight C.bold) $ "privé"
                        ", "
                        H.span H.! style (C.fontWeight C.bold) $ "sécurisé"
                        " et "
                        H.span H.! style (C.fontWeight C.bold) $ "toujours à jour"
                        "."
                      H.table
                        H.! style (C.marginTop $ C.px 20)
                        $ do
                          H.td H.! style (C.verticalAlign C.vAlignTop) $ "📖"
                          H.td H.! style (C.paddingLeft $ C.px 10) $ "Ajoutez des contacts. Une bonne fois pour toutes."
                      H.table
                        H.! style (C.marginTop $ C.px 20)
                        $ do
                          H.td H.! style (C.verticalAlign C.vAlignTop) $ "😎"
                          H.td H.! style (C.paddingLeft $ C.px 10) $ "Gérez uniquement vos coordonnées, vos contacts gèrent les leurs."
                      H.table
                        H.! style (C.marginTop $ C.px 20)
                        $ do
                          H.td H.! style (C.verticalAlign C.vAlignTop) $ "🔒"
                          H.td H.! style (C.paddingLeft $ C.px 10) $ "Gardez le contrôle : seuls vos contacts peuvent consulter vos coordonnées."
                      H.div H.! style (C.marginTop $ C.px 20) $ "Dites adieu aux numéros de téléphone expirés ! Finis les formulaires à chaque faire-part ! Plus besoin de prévenir la terre entière quand on change de numéro, d'adresse email, ou quand on déménage ..."
                      H.div H.! style (C.marginTop $ C.px 20) $ "À bientôt sur CoRépertoire !"
                      H.table
                        H.! style
                          ( do
                              C.marginTop $ C.px 32
                              C.width $ C.pct 100
                          )
                        $ do
                          H.td H.! style (C.textAlign C.center) $
                            H.a
                              H.! style
                                ( do
                                    C.backgroundColor $ C.rgb 85 191 209
                                    C.color C.white
                                    C.padding (C.px 12) (C.px 24) (C.px 12) (C.px 24)
                                    C.borderRadius (C.px 3) (C.px 3) (C.px 3) (C.px 3)
                                    C.textDecoration C.none
                                )
                              H.! HA.href (H.textValue "https://corepertoire.com")
                              $ "Créer mon compte"
          mail = simpleMail (fromAddress from) (toAddress email) [] [] subject [body, html]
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

style :: C.Css -> H.Attribute
style list =
  HA.style $
    H.textValue $
      toStrict $
        C.renderWith C.htmlInline [] list

infixl 0 |>

(|>) :: a -> (a -> b) -> b
x |> f = f x

-- Helpers

fromAddress :: From -> Address
fromAddress (From name email) = Address (Just name) email

toAddress :: D.Email -> [Address]
toAddress email = [Address Nothing (D.rawEmail email)]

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
