module Endpoint exposing
    ( Endpoint(..)
    , account
    , delete
    , forgot
    , get
    , login
    , post
    , reset
    , user
    , users
    , verify
    )

import Http exposing (Body, Expect, emptyBody)
import Url.Builder exposing (QueryParameter, crossOrigin)


type Endpoint
    = Endpoint String


account : String -> Endpoint
account host =
    url host [ "account" ] []


verify : String -> Endpoint
verify host =
    url host [ "account", "verify" ] []


login : String -> Endpoint
login host =
    url host [ "login" ] []


forgot : String -> Endpoint
forgot host =
    url host [ "login", "forgot" ] []


reset : String -> Endpoint
reset host =
    url host [ "login", "reset" ] []


user : String -> Endpoint
user host =
    url host [ "user" ] []


users : String -> Endpoint
users host =
    url host [ "users" ] []



-- helpers


url : String -> List String -> List QueryParameter -> Endpoint
url host pathComponents queryParams =
    crossOrigin host pathComponents queryParams
        |> Endpoint


unwrap : Endpoint -> String
unwrap (Endpoint urlString) =
    urlString


get : { endpoint : Endpoint, expect : Expect msg } -> Cmd msg
get { endpoint, expect } =
    Http.riskyRequest
        { method = "GET"
        , headers = []
        , url = unwrap endpoint
        , body = emptyBody
        , expect = expect
        , timeout = Nothing
        , tracker = Nothing
        }


post : { endpoint : Endpoint, body : Body, expect : Expect msg } -> Cmd msg
post { endpoint, body, expect } =
    Http.riskyRequest
        { method = "POST"
        , headers = []
        , url = unwrap endpoint
        , body = body
        , expect = expect
        , timeout = Nothing
        , tracker = Nothing
        }


delete : { endpoint : Endpoint, body : Body, expect : Expect msg } -> Cmd msg
delete { endpoint, body, expect } =
    Http.riskyRequest
        { method = "DELETE"
        , headers = []
        , url = unwrap endpoint
        , body = body
        , expect = expect
        , timeout = Nothing
        , tracker = Nothing
        }
