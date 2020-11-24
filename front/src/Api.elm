module Api exposing
    ( acceptRequest
    , connect
    , createAccount
    , deleteAccount
    , fetchPerson
    , forgotPassword
    , getContactDetails
    , getContacts
    , getCurrentUserDetails
    , getReceivedRequests
    , getSentRequests
    , ignoreRequest
    , login
    , logout
    , postRequest
    , putCurrentUserDetails
    , resetPassword
    , searchUsers
    , verifyEmail
    )

import AccountData exposing (AccountData)
import Auth exposing (Auth)
import Contact exposing (Contact)
import CurrentUser exposing (CurrentUser)
import Email exposing (Email)
import Endpoint exposing (delete, get, post, put, requests)
import Host exposing (Host)
import Http exposing (Error, emptyBody, expectJson, expectWhatever, jsonBody)
import Json.Decode as D
import Json.Encode as E
import Password exposing (Password)
import Person exposing (Person)
import ReceivedRequest exposing (ReceivedRequest, ReceivedRequestId)
import ResetToken exposing (ResetToken)
import SentRequest exposing (SentRequest)
import User exposing (User)
import UserDetails exposing (UserDetails)
import UserId exposing (UserId)
import VerificationCode exposing (VerificationCode)


createAccount : Host -> AccountData -> (Result Error () -> msg) -> Cmd msg
createAccount host data msg =
    post
        { endpoint = Endpoint.account host
        , body = jsonBody <| AccountData.encode data
        , expect = expectWhatever msg
        }


verifyEmail : Host -> Email -> VerificationCode -> (Result Error () -> msg) -> Cmd msg
verifyEmail host email token msg =
    post
        { endpoint = Endpoint.verify host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", Email.toValue email )
                    , ( "code", VerificationCode.encode token )
                    ]
        , expect = expectWhatever msg
        }


login : Host -> Auth -> (Result Error CurrentUser -> msg) -> Cmd msg
login host auth msg =
    post
        { endpoint = Endpoint.login host
        , body = jsonBody <| Auth.encode auth
        , expect = expectJson msg CurrentUser.decoder
        }


logout : Host -> (Result Error () -> msg) -> Cmd msg
logout host msg =
    delete
        { endpoint = Endpoint.login host
        , body = emptyBody
        , expect = expectWhatever msg
        }


connect : Host -> (Result Error CurrentUser -> msg) -> Cmd msg
connect host msg =
    get
        { endpoint = Endpoint.login host
        , expect = expectJson msg CurrentUser.decoder
        }


deleteAccount : Host -> Auth -> (Result Error () -> msg) -> Cmd msg
deleteAccount host auth msg =
    delete
        { endpoint = Endpoint.account host
        , body = jsonBody <| Auth.encode auth
        , expect = expectWhatever msg
        }


forgotPassword : Host -> Email -> (Result Error () -> msg) -> Cmd msg
forgotPassword host email msg =
    post
        { endpoint = Endpoint.forgot host
        , body = jsonBody <| Email.toValue email
        , expect = expectWhatever msg
        }


resetPassword : Host -> Email -> Password -> ResetToken -> (Result Error () -> msg) -> Cmd msg
resetPassword host email password token msg =
    post
        { endpoint = Endpoint.reset host
        , body =
            jsonBody <|
                E.object
                    [ ( "email", Email.toValue email )
                    , ( "password", Password.encode password )
                    , ( "token", ResetToken.encode token )
                    ]
        , expect = expectWhatever msg
        }



-- users


searchUsers : Host -> String -> (Result Error (List User) -> msg) -> Cmd msg
searchUsers host query msg =
    get
        { endpoint = Endpoint.searchUsers host query
        , expect = expectJson msg (D.list User.decoder)
        }


fetchPerson : Host -> UserId -> (Result Error Person -> msg) -> Cmd msg
fetchPerson host userId msg =
    get
        { endpoint = Endpoint.users host userId
        , expect = expectJson msg Person.decoder
        }



-- current user


getCurrentUserDetails : Host -> (Result Error UserDetails -> msg) -> Cmd msg
getCurrentUserDetails host msg =
    get
        { endpoint = Endpoint.user host
        , expect = expectJson msg UserDetails.decoder
        }


putCurrentUserDetails : Host -> UserDetails -> (Result Error () -> msg) -> Cmd msg
putCurrentUserDetails host userDetails msg =
    put
        { endpoint = Endpoint.user host
        , body = jsonBody <| UserDetails.toValue userDetails
        , expect = expectWhatever msg
        }



-- request


postRequest : Host -> UserId -> (Result Error () -> msg) -> Cmd msg
postRequest host id msg =
    post
        { endpoint = Endpoint.requests host
        , body = jsonBody <| UserId.toValue id
        , expect = expectWhatever msg
        }


getSentRequests : Host -> (Result Error (List SentRequest) -> msg) -> Cmd msg
getSentRequests host msg =
    get
        { endpoint = Endpoint.sentRequests host
        , expect = expectJson msg (D.list SentRequest.decoder)
        }


getReceivedRequests : Host -> (Result Error (List ReceivedRequest) -> msg) -> Cmd msg
getReceivedRequests host msg =
    get
        { endpoint = Endpoint.receivedRequests host
        , expect = expectJson msg (D.list ReceivedRequest.decoder)
        }


acceptRequest : Host -> ReceivedRequestId -> (Result Error () -> msg) -> Cmd msg
acceptRequest host requestId msg =
    put
        { endpoint = Endpoint.requestsAccept host
        , body = jsonBody <| ReceivedRequest.toValue requestId
        , expect = expectWhatever msg
        }


ignoreRequest : Host -> ReceivedRequestId -> (Result Error () -> msg) -> Cmd msg
ignoreRequest host requestId msg =
    put
        { endpoint = Endpoint.requestsIgnore host
        , body = jsonBody <| ReceivedRequest.toValue requestId
        , expect = expectWhatever msg
        }



-- contact


getContacts : Host -> (Result Error (List Contact) -> msg) -> Cmd msg
getContacts host msg =
    get
        { endpoint = Endpoint.contacts host
        , expect = expectJson msg (D.list Contact.decoder)
        }


getContactDetails : Host -> UserId -> (Result Error UserDetails -> msg) -> Cmd msg
getContactDetails host contactId msg =
    get
        { endpoint = Endpoint.contact host contactId
        , expect = expectJson msg UserDetails.decoder
        }
