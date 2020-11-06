module Api exposing
    ( acceptRequest
    , connect
    , createAccount
    , deleteAccount
    , denyRequest
    , forgotPassword
    , getContacts
    , getPersons
    , getRequestsReceived
    , getRequestsSend
    , getUser
    , login
    , logout
    , postRequest
    , resetPassword
    , verifyEmail
    )

import AccountData exposing (AccountData)
import Auth exposing (Auth)
import Contact exposing (Contact)
import Email_ as Email exposing (Email)
import Endpoint exposing (delete, get, post, put, requests)
import Http exposing (Error, emptyBody, expectJson, expectWhatever, jsonBody)
import Json.Decode as D
import Json.Encode as E
import Password exposing (Password)
import Person exposing (Person, PersonId)
import RequestReceived exposing (RequestReceived, RequestReceivedId)
import RequestSent exposing (RequestSent)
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


getPersons : String -> (Result Error (List Person) -> msg) -> Cmd msg
getPersons host msg =
    get
        { endpoint = Endpoint.persons host
        , expect = expectJson msg (D.list Person.decoder)
        }


getUser : String -> (Result Error User -> msg) -> Cmd msg
getUser host msg =
    get
        { endpoint = Endpoint.user host
        , expect = expectJson msg User.decoder
        }



-- request


postRequest : String -> PersonId -> (Result Error () -> msg) -> Cmd msg
postRequest host id msg =
    post
        { endpoint = Endpoint.requests host
        , body = jsonBody <| Person.toValue id
        , expect = expectWhatever msg
        }


getRequestsSend : String -> (Result Error (List RequestSent) -> msg) -> Cmd msg
getRequestsSend host msg =
    get
        { endpoint = Endpoint.requestsSend host
        , expect = expectJson msg (D.list RequestSent.decoder)
        }


getRequestsReceived : String -> (Result Error (List RequestReceived) -> msg) -> Cmd msg
getRequestsReceived host msg =
    get
        { endpoint = Endpoint.requestsReceived host
        , expect = expectJson msg (D.list RequestReceived.decoder)
        }


acceptRequest : String -> RequestReceivedId -> (Result Error () -> msg) -> Cmd msg
acceptRequest host requestId msg =
    put
        { endpoint = Endpoint.requestsAccept host
        , body = jsonBody <| RequestReceived.toValue requestId
        , expect = expectWhatever msg
        }


denyRequest : String -> RequestReceivedId -> (Result Error () -> msg) -> Cmd msg
denyRequest host requestId msg =
    put
        { endpoint = Endpoint.requestsDeny host
        , body = jsonBody <| RequestReceived.toValue requestId
        , expect = expectWhatever msg
        }


getContacts : String -> (Result Error (List Contact) -> msg) -> Cmd msg
getContacts host msg =
    get
        { endpoint = Endpoint.contacts host
        , expect = expectJson msg (D.list Contact.decoder)
        }
