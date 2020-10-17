module Endpoint exposing (Endpoint(..), account, login, post)

import Http exposing (Body, Expect)
import Url.Builder exposing (QueryParameter, crossOrigin)


type Endpoint
    = Endpoint String


account : String -> Endpoint
account host =
    url host [ "account" ] []


login : String -> Endpoint
login host =
    url host [ "login" ] []



-- helpers


url : String -> List String -> List QueryParameter -> Endpoint
url host pathComponents queryParams =
    crossOrigin host pathComponents queryParams
        |> Endpoint


unwrap : Endpoint -> String
unwrap (Endpoint urlString) =
    urlString


post : { endpoint : Endpoint, body : Body, expect : Expect msg } -> Cmd msg
post { endpoint, body, expect } =
    Http.post
        { url = unwrap endpoint
        , body = body
        , expect = expect
        }
