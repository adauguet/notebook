module Api exposing
    ( connect
    , createAccount
    , createUser
    , deleteAccount
    , forgotPassword
    , getUser
    , getUsers
    , login
    , logout
    , resetPassword
    , verifyEmail
    )

import AccountData exposing (AccountData)
import Auth exposing (Auth)
import Email_ as Email exposing (Email)
import Endpoint exposing (delete, get, post)
import Http exposing (Error, emptyBody, expectJson, expectWhatever, jsonBody)
import Json.Decode as D
import Json.Encode as E
import Password exposing (Password)
import ResetToken exposing (ResetToken)
import User exposing (User)
import VerificationCode exposing (VerificationCode)


createAccount : String -> AccountData -> (Result Error () -> msg) -> Cmd msg
createAccount host data msg =
    post
        { endpoint = Endpoint.account host
        , body = jsonBody <| AccountData.encode data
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


login : String -> Auth -> (Result Error User -> msg) -> Cmd msg
login host auth msg =
    post
        { endpoint = Endpoint.login host
        , body = jsonBody <| Auth.encode auth
        , expect = expectJson msg User.decoder
        }


logout : String -> (Result Error () -> msg) -> Cmd msg
logout host msg =
    delete
        { endpoint = Endpoint.login host
        , body = emptyBody
        , expect = expectWhatever msg
        }


connect : String -> (Result Error User -> msg) -> Cmd msg
connect host msg =
    get
        { endpoint = Endpoint.login host
        , expect = expectJson msg User.decoder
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


createUser : String -> User -> (Result Error () -> msg) -> Cmd msg
createUser host user msg =
    post
        { endpoint = Endpoint.user host
        , body = jsonBody <| User.encode user
        , expect = expectWhatever msg
        }


getUsers : String -> (Result Error (List User) -> msg) -> Cmd msg
getUsers host msg =
    get
        { endpoint = Endpoint.users host
        , expect = expectJson msg (D.list User.decoder)
        }


getUser : String -> (Result Error User -> msg) -> Cmd msg
getUser host msg =
    get
        { endpoint = Endpoint.user host
        , expect = expectJson msg User.decoder
        }
