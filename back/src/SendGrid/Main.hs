module SendGrid.Main where

import ClassyPrelude
import qualified Clay as C
import Data.Has
import qualified Domain.Types as D
import Network.Mail.Mime hiding (simpleMail)
import Network.Mail.SMTP (sendMailWithLogin', simpleMail)
import SendGrid.Config
import qualified Text.Blaze.Html as H
import Text.Blaze.Html.Renderer.Text
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as HA

type SG r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: SG r m => (Config -> IO a) -> m a
withConfig action = do
  config <- asks getter
  liftIO $ action (config)

sendVerificationEmail :: SG r m => D.Email -> D.VerificationCode -> m ()
sendVerificationEmail email vCode =
  let from = Address (Just "Notebook") "person19@example.com"
      to = [Address Nothing (D.rawEmail email)]
      subject = "Verify your email"
      body = plainPart $ fromStrict $ "Here is your verification code: " ++ vCode
      html = htmlPart $
        renderHtml $ do
          H.style $ H.toHtml buttonCss
          H.a H.! HA.href (H.textValue $ "http://localhost:3000/account/verify?code=" ++ vCode) H.! HA.target "_blank" $ do
            H.button "Valider Email"
      mail = simpleMail from to [] [] subject [body, html]
   in withConfig
        ( \config ->
            sendMailWithLogin'
              (configServer config)
              (fromInteger $ configPort config)
              (configUsername config)
              (configApiKey config)
              mail
        )

buttonCss :: Text
buttonCss =
  let color = C.rgb 52 142 218
   in toStrict $
        C.render $
          C.button C.? do
            C.boxSizing C.borderBox
            C.borderColor color
            C.fontWeight $ (C.weight 400)
            C.textDecoration C.none
            C.display C.inlineBlock
            margin (C.px 0)
            C.color C.white
            C.backgroundColor color
            C.border C.solid (C.px 1) color
            borderRadius (C.px 2)
            C.fontSize (C.px 14)
            padding2 (C.px 12) (C.px 45)

-- Helpers

margin :: C.Size a -> C.Css
margin size =
  C.margin size size size size

borderRadius :: C.Size a -> C.Css
borderRadius value =
  C.borderRadius value value value value

padding2 :: C.Size a -> C.Size a -> C.Css
padding2 verticalPadding horizontalPadding =
  C.padding verticalPadding horizontalPadding verticalPadding horizontalPadding
