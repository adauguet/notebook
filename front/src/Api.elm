module Api exposing (createAccount, login)

import Auth exposing (Auth)
import Endpoint exposing (post)
import Http exposing (Error, expectWhatever, jsonBody)
import Json.Encode as E


createAccount : String -> Auth -> (Result Error () -> msg) -> Cmd msg
createAccount host { email, password } msg =
    post
        { endpoint = Endpoint.account host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", E.string <| Auth.rawEmail email )
                    , ( "password", E.string <| Auth.rawPassword password )
                    ]
        , expect = expectWhatever msg
        }


login : String -> Auth -> (Result Error () -> msg) -> Cmd msg
login host { email, password } msg =
    post
        { endpoint = Endpoint.login host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", E.string <| Auth.rawEmail email )
                    , ( "password", E.string <| Auth.rawPassword password )
                    ]
        , expect = expectWhatever msg
        }
