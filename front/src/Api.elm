module Api exposing
    ( acceptRequest
    , cancelRequest
    , connect
    , createAccount
    , deleteAccount
    , fetchPerson
    , forgotPassword
    , getContactDetails
    , getContacts
    , getCurrentUserCounters
    , getCurrentUserDetails
    , getReceivedRequests
    , getSentRequests
    , getUsersCount
    , ignoreRequest
    , login
    , logout
    , postInvite
    , postRequest
    , putCurrentUserDetails
    , resetPassword
    , searchDirectory
    , searchUsers
    , verifyEmail
    )

import AccountData exposing (AccountData)
import Auth exposing (Auth)
import Contact exposing (Contact)
import Counters exposing (Counters)
import CurrentUser exposing (CurrentUser)
import DirectoryUser exposing (DirectoryUser)
import Email exposing (Email)
import Endpoint exposing (delete, get, post, put, requests)
import Host exposing (Host)
import Http exposing (Error, emptyBody, expectJson, expectWhatever, jsonBody)
import Json.Decode as D
import Json.Encode as E
import Password exposing (Password)
import Person exposing (Person)
import RequestedUser exposing (RequestedUser)
import RequestingUser exposing (RequestingUser)
import ResetToken exposing (ResetToken)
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


searchDirectory : Host -> String -> (Result Error (List DirectoryUser) -> msg) -> Cmd msg
searchDirectory host query msg =
    get
        { endpoint = Endpoint.searchUsers_ host query
        , expect = expectJson msg (D.list DirectoryUser.decoder)
        }


fetchPerson : Host -> UserId -> (Result Error Person -> msg) -> Cmd msg
fetchPerson host userId msg =
    get
        { endpoint = Endpoint.users host userId
        , expect = expectJson msg Person.decoder
        }


getUsersCount : Host -> (Result Error Int -> msg) -> Cmd msg
getUsersCount host msg =
    get
        { endpoint = Endpoint.usersCount host
        , expect = expectJson msg D.int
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


getCurrentUserCounters : Host -> (Result Error Counters -> msg) -> Cmd msg
getCurrentUserCounters host msg =
    get
        { endpoint = Endpoint.counters host
        , expect = expectJson msg Counters.decoder
        }



-- requests


postRequest : Host -> UserId -> (Result Error () -> msg) -> Cmd msg
postRequest host id msg =
    post
        { endpoint = Endpoint.requests host
        , body = jsonBody <| UserId.toValue id
        , expect = expectWhatever msg
        }


cancelRequest : Host -> UserId -> (Result Error () -> msg) -> Cmd msg
cancelRequest host id msg =
    delete
        { endpoint = Endpoint.requests host
        , body = jsonBody <| UserId.toValue id
        , expect = expectWhatever msg
        }


getSentRequests : Host -> (Result Error (List RequestedUser) -> msg) -> Cmd msg
getSentRequests host msg =
    get
        { endpoint = Endpoint.sentRequests host
        , expect = expectJson msg (D.list RequestedUser.decoder)
        }


getReceivedRequests : Host -> (Result Error (List RequestingUser) -> msg) -> Cmd msg
getReceivedRequests host msg =
    get
        { endpoint = Endpoint.receivedRequests host
        , expect = expectJson msg (D.list RequestingUser.decoder)
        }


acceptRequest : Host -> UserId -> (Result Error () -> msg) -> Cmd msg
acceptRequest host id msg =
    put
        { endpoint = Endpoint.acceptRequest host
        , body = jsonBody <| UserId.toValue id
        , expect = expectWhatever msg
        }


ignoreRequest : Host -> UserId -> (Result Error () -> msg) -> Cmd msg
ignoreRequest host id msg =
    put
        { endpoint = Endpoint.ignoreRequest host
        , body = jsonBody <| UserId.toValue id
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



-- invites


postInvite : Host -> Email -> (Result Error () -> msg) -> Cmd msg
postInvite host email msg =
    post
        { endpoint = Endpoint.invites host
        , body = jsonBody <| Email.toValue email
        , expect = expectWhatever msg
        }
