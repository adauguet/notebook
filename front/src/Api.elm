module Api exposing
    ( connect
    , createAccount
    , deleteAccount
    , forgotPassword
    , login
    , logout
    , resetPassword
    , verifyEmail
    )

import Auth exposing (Auth)
import Email_ as Email exposing (Email)
import Endpoint exposing (delete, get, post)
import Http exposing (Error, emptyBody, expectWhatever, jsonBody)
import Json.Encode as E
import Password exposing (Password)
import ResetToken exposing (ResetToken)
import VerificationCode exposing (VerificationCode)


createAccount : String -> Auth -> (Result Error () -> msg) -> Cmd msg
createAccount host auth msg =
    post
        { endpoint = Endpoint.account host
        , body = jsonBody <| Auth.encode auth
        , expect = expectWhatever msg
        }


verifyEmail : String -> Email -> VerificationCode -> (Result Error () -> msg) -> Cmd msg
verifyEmail host email token msg =
    post
        { endpoint = Endpoint.verify host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", Email.encode email )
                    , ( "code", VerificationCode.encode token )
                    ]
        , expect = expectWhatever msg
        }


login : String -> Auth -> (Result Error () -> msg) -> Cmd msg
login host auth msg =
    post
        { endpoint = Endpoint.login host
        , body = jsonBody <| Auth.encode auth
        , expect = expectWhatever msg
        }


logout : String -> (Result Error () -> msg) -> Cmd msg
logout host msg =
    delete
        { endpoint = Endpoint.login host
        , body = emptyBody
        , expect = expectWhatever msg
        }


connect : String -> (Result Error () -> msg) -> Cmd msg
connect host msg =
    get
        { endpoint = Endpoint.login host
        , expect = expectWhatever msg
        }


deleteAccount : String -> Auth -> (Result Error () -> msg) -> Cmd msg
deleteAccount host auth msg =
    delete
        { endpoint = Endpoint.account host
        , body = jsonBody <| Auth.encode auth
        , expect = expectWhatever msg
        }


forgotPassword : String -> Email -> (Result Error () -> msg) -> Cmd msg
forgotPassword host email msg =
    post
        { endpoint = Endpoint.forgot host
        , body = jsonBody <| Email.encode email
        , expect = expectWhatever msg
        }


resetPassword : String -> Email -> Password -> ResetToken -> (Result Error () -> msg) -> Cmd msg
resetPassword host email password token msg =
    post
        { endpoint = Endpoint.reset host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", Email.encode email )
                    , ( "password", Password.encode password )
                    , ( "token", ResetToken.encode token )
                    ]
        , expect = expectWhatever msg
        }
