{-# LANGUAGE ScopedTypeVariables #-}

module Scotty.API (app, main) where

import ClassyPrelude hiding (delete)
import Domain.Types
import Katip
import Network.HTTP.Types.Status
import Network.Wai (Application, Response)
import Network.Wai.Handler.Warp
import Network.Wai.Middleware.RequestLogger
import qualified Scotty.Account as Account
import qualified Scotty.CORS as CORS
import Scotty.Config
import qualified Scotty.Contact as Contact
import qualified Scotty.Login as Login
import qualified Scotty.Request as Request
import qualified Scotty.User as User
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
  middleware CORS.middleware

  get "/health" $ status status200 >> finish

  post "/account" Account.create
  delete "/account" $ Account.delete conf
  post "/account/verify" Account.verifyEmail

  post "/login" $ Login.login conf
  get "/login" Login.connect
  delete "/login" $ Login.logout conf
  post "/login/forgot" Login.forgot
  post "/login/reset" Login.resetPassword

  get "/user" User.getUserDetails
  put "/user" User.putUserDetails

  get "/users/search" Users.search
  get "/users/:id" Users.fetch

  post "/requests" Request.create
  get "/requests/sent" Request.fetchSent
  get "/requests/received" Request.fetchReceived
  put "/requests/accept" Request.accept
  put "/requests/ignore" Request.ignore

  get "/contacts" Contact.fetchAll
  get "/contacts/:id" Contact.fetch