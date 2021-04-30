{-# LANGUAGE DataKinds #-}
{-# LANGUAGE ScopedTypeVariables #-}
{-# LANGUAGE TypeOperators #-}

module Servant.API where

import ClassyPrelude
import Network.Wai.Handler.Warp
import Servant
import qualified Servant.CarddavMethod as CarddavMethod
import Xmlbf

-- type HealthAPI = "health" :> GetNoContent '[] NoContent

-- healthAPI :: Proxy HealthAPI
-- healthAPI = Proxy

-- server1 :: Server HealthAPI
-- server1 = return NoContent

-- app1 :: Application
-- app1 = serve healthAPI server1

type UserAPI =
  "health" :> GetNoContent
    :<|> "propfind" :> CarddavMethod.Propfind '[PlainText] NoContent
    :<|> "report" :> CarddavMethod.Report '[PlainText] NoContent

-- <?xml version="1.0" encoding="UTF-8"?>
-- <A:propfind
--     xmlns:A="DAV:">
--     <A:prop>
--         <A:current-user-principal/>
--         <A:principal-URL/>
--         <A:resourcetype/>
--     </A:prop>
-- </A:propfind>

newtype Propfind = Propfind
  { prop_ :: Prop
  }

instance FromXml Propfind where
  fromXml = pElement "propfind" $ do
    prop <- pElement "prop" fromXml
    pure (Propfind prop)

data Prop = Prop
  { currentUserPrincipal :: Bool,
    principalURL :: Bool,
    resourceType :: Bool
  }

instance FromXml Prop where
  fromXml = pElement "prop" $ do
    currentUserPrincipal_ <- pElement "current-user-principal" (fmap (const True) pEndOfInput)
    principalURL_ <- pElement "principal-url" (fmap (const True) pEndOfInput)
    resourceType_ <- pElement "resource-type" (fmap (const True) pEndOfInput)
    pure (Prop currentUserPrincipal_ principalURL_ resourceType_)

server :: Server UserAPI
server =
  return NoContent
    :<|> return NoContent
    :<|> return NoContent

api :: Proxy UserAPI
api = Proxy

-- 'serve' comes from servant and hands you a WAI Application,
-- which you can think of as an "abstract" web application,
-- not yet a webserver.
app1 :: Application
app1 = serve api server

main :: IO ()
main = run 8080 app1