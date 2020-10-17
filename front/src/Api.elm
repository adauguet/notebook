module Api exposing (Endpoint, createAccount)

import Auth exposing (Auth)
import Http exposing (Error, expectWhatever, jsonBody)
import Json.Encode as E
import Url.Builder exposing (QueryParameter, crossOrigin)


createAccount : String -> Auth -> (Result Error () -> msg) -> Cmd msg
createAccount host { email, password } msg =
    post
        { endpoint = account host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", E.string <| Auth.rawEmail email )
                    , ( "password", E.string <| Auth.rawPassword password )
                    ]
        , expect = expectWhatever msg
        }



-- Endpoint


type Endpoint
    = Endpoint String


account : String -> Endpoint
account host =
    url host [ "account" ] []


url : String -> List String -> List QueryParameter -> Endpoint
url host pathComponents queryParams =
    crossOrigin host pathComponents queryParams
        |> Endpoint


unwrap : Endpoint -> String
unwrap (Endpoint urlString) =
    urlString



-- post : { endpoint : Endpoint, body : Http.Body, expect : Http.Expect msg } -> Cmd msg
-- post { endpoint, body, expect } =
--     Http.post
--         { url = unwrap endpoint
--         , body = body
--         , expect = expect
--         }


post : { endpoint : Endpoint, body : Http.Body, expect : Http.Expect a } -> Cmd a
post { endpoint, body, expect } =
    Http.riskyRequest
        { method = "post"
        , headers = []
        , url = unwrap endpoint
        , body = body
        , expect = expect
        , timeout = Nothing
        , tracker = Nothing
        }
