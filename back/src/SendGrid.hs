module SendGrid where

import ClassyPrelude
import qualified Clay as C
import Data.Aeson.Casing (aesonPrefix, snakeCase)
import Data.Aeson.Types
import Data.Has
import qualified Domain.Types as D
import Network.Mail.Mime hiding (simpleMail)
import Network.Mail.SMTP (Password, UserName, sendMailWithLogin', simpleMail)
import Network.Socket (HostName)
import Network.URL
import qualified Text.Blaze.Html as H
import Text.Blaze.Html.Renderer.Text
import qualified Text.Blaze.Html5 as H
import qualified Text.Blaze.Html5.Attributes as HA

data Config = Config
  { configServer :: HostName,
    configPort :: Integer,
    configUsername :: UserName,
    configApiKey :: Password
  }
  deriving (Generic, Show)

instance FromJSON Config where
  parseJSON = genericParseJSON $ aesonPrefix snakeCase

type SG r m = (Has Config r, MonadIO m, MonadReader r m)

withConfig :: SG r m => (Config -> IO a) -> m a
withConfig action = do
  config <- asks getter
  liftIO $ action (config)

verificationEmail :: D.Email -> D.VerificationCode -> Mail
verificationEmail email vCode =
  let subject = "Verify your email"
      body = plainPart $ fromStrict $ "Here is your verification code: " ++ vCode
      url = verifyURL email vCode
      html = htmlPart $
        renderHtml $ do
          H.style $ H.toHtml buttonCss
          H.a H.! HA.href (H.textValue $ pack url) H.! HA.target "_blank" $ do
            H.button "Verify Email"
   in simpleMail from (to email) [] [] subject [body, html]

verifyURL :: D.Email -> D.VerificationCode -> String
verifyURL email vCode =
  exportURL $
    URL
      { url_type = localhost,
        url_path = "account/verify",
        url_params =
          [ ("email", unpack $ D.rawEmail email),
            ("code", unpack vCode)
          ]
      }

resetPasswordEmail :: D.Email -> D.ResetToken -> Mail
resetPasswordEmail email token =
  let subject = "Reset your password"
      body = plainPart $ fromStrict $ "Here is your reset token: " ++ token
      url = resetURL email token

      html = htmlPart $
        renderHtml $ do
          H.style $ H.toHtml buttonCss
          H.a H.! HA.href (H.textValue $ pack url) H.! HA.target "_blank" $ do
            H.button "Reset password"
   in simpleMail from (to email) [] [] subject [body, html]

resetURL :: D.Email -> D.ResetToken -> String
resetURL email token =
  exportURL $
    URL
      { url_type = localhost,
        url_path = "login/reset",
        url_params =
          [ ("email", unpack $ D.rawEmail email),
            ("token", unpack token)
          ]
      }

localhost :: URLType
localhost =
  Absolute $
    Host
      { protocol = HTTP False,
        host = "localhost",
        port = Just 8000
      }

-- data MyURL = MyURL URL

-- instance FromJSON MyURL where
--   parseJSON =
--     withText
--       "MyURL"
--       ( \urlString ->
--           case importURL $ unpack urlString of
--             Nothing ->
--               fail "could not parse URL string"
--             Just url ->
--               return $ MyURL url
--       )

-- Helpers

from :: Address
from = Address (Just "Notebook") "person19@example.com"

to :: D.Email -> [Address]
to email = [Address Nothing (D.rawEmail email)]

send :: (SG r m) => Mail -> m ()
send mail =
  withConfig
    ( \config ->
        sendMailWithLogin'
          (configServer config)
          (fromInteger $ configPort config)
          (configUsername config)
          (configApiKey config)
          mail
    )

-- Css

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

margin :: C.Size a -> C.Css
margin size =
  C.margin size size size size

borderRadius :: C.Size a -> C.Css
borderRadius value =
  C.borderRadius value value value value

padding2 :: C.Size a -> C.Size a -> C.Css
padding2 verticalPadding horizontalPadding =
  C.padding verticalPadding horizontalPadding verticalPadding horizontalPadding
