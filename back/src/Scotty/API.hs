{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Scotty.API (app, main) where

import ClassyPrelude hiding (delete)
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Network.Wai
import Network.Wai.Handler.Warp
import Network.Wai.Middleware.RequestLogger
import qualified Scotty.Account as Account
import qualified Scotty.CORS as CORS
import qualified Scotty.Card as Card
import qualified Scotty.Cards as Cards
import Scotty.Config
import qualified Scotty.Contact as Contact
import qualified Scotty.ContactDetails as ContactDetails
import qualified Scotty.CurrentUser as CurrentUser
import qualified Scotty.Form as Form
import qualified Scotty.Invite as Invite
import qualified Scotty.Login as Login
import qualified Scotty.Request as Request
import qualified Scotty.Users as Users
import Web.Scotty.Trans

type API r m = (MonadIO m, AuthService m, KatipContext m)

main :: API r m => Config -> (m Response -> IO Response) -> IO ()
main config runner =
  app config runner >>= run (configPort config)

app :: API r m => Config -> (m Response -> IO Response) -> IO Application
app config runner = do
  scottyAppT runner (routes config)

routes :: API r m => Config -> ScottyT LText m ()
routes conf = do
  middleware logStdout
  middleware $ CORS.middleware $ encodeUtf8 <$> configOrigins conf

  get "/health" $ status status200 >> finish

  post "/account" Account.create
  delete "/account" $ Account.delete conf
  post "/account/verify" Account.verifyEmail

  post "/login" $ Login.login conf
  get "/login" Login.connect
  delete "/login" $ Login.logout conf
  post "/login/forgot" Login.forgot
  post "/login/reset" Login.resetPassword

  get "/user" CurrentUser.getDetails
  put "/user" CurrentUser.putDetails
  get "/user/counters" CurrentUser.getCounters
  put "/user/name" CurrentUser.putName
  put "/user/phones" CurrentUser.putPhones
  put "/user/emails" CurrentUser.putEmails
  put "/user/addresses" CurrentUser.putAddresses
  put "/user/onboarding" CurrentUser.completeOnboarding

  get "/users/search" Users.search
  get "/users/search2" Users.search2
  get "/users/:id" Users.fetch

  post "/requests" Request.create
  get "/requests/sent" Request.fetchSent
  get "/requests/received" Request.fetchReceived
  put "/requests/accept" Request.accept
  put "/requests/ignore" Request.ignore
  delete "/requests" Request.cancel

  get "/contacts" Contact.fetchAll
  get "/contacts/:id" ContactDetails.fetch
  -- get "/v2/contacts" Contact.fetchAll

  post "/invites" Invite.create

  post "/cards" Cards.create

  post "/card" Card.create

  put "/cards/:id" Cards.update
  delete "/cards/:id" Cards.delete
  get "/cards/:id" Cards.get

  get "/forms" Form.fetchAll
  post "/forms" Form.create
  get "/forms/:id" Form.get
  put "/forms/:id" Form.put
  delete "/forms/:id" Form.delete
  get "/forms/:id/answers" Form.getAnswers

  get "/form/:uuid" Form.getByUUID
  post "/form/:uuid" Form.postAnswers
