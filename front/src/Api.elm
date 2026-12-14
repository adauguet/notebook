module Api exposing
    ( acceptRequest
    , cancelRequest
    , connect
    , createAccount
    , createForm
    , deleteAccount
    , deleteForm
    , forgotPassword
    , getCard
    , getContacts
    , getCurrentUserCounters
    , getCurrentUserDetails
    , getForm
    , getFormAnswers
    , getFormByUUID
    , getForms
    , getReceivedRequests
    , getSentRequests
    , getUser
    , getUsersCount
    , ignoreRequest
    , login
    , logout
    , postFormAnswers
    , postInvite
    , postRequest
    , putCurrentUserDetails
    , putForm
    , resetPassword
    , searchDirectory
    , uploadProfilePicture
    , verifyEmail
    )

import AccountData exposing (AccountData)
import Auth exposing (Auth)
import Card exposing (Card)
import CardDAVHost exposing (CardDAVHost)
import Contact exposing (Contact)
import Counters exposing (Counters)
import CurrentUser exposing (CurrentUser)
import DirectoryUser exposing (DirectoryUser)
import Email exposing (Email)
import Endpoint exposing (delete, get, post, put)
import File exposing (File)
import Form exposing (Form)
import FormAnswer exposing (FormAnswer)
import FormAnswerData exposing (FormAnswerData)
import FormData exposing (FormData)
import FormId exposing (FormId)
import Host exposing (Host)
import Http exposing (Error, emptyBody, expectJson, expectString, expectWhatever, filePart, jsonBody, multipartBody)
import Json.Decode as D
import Json.Encode as E
import Password exposing (Password)
import RequestedUser exposing (RequestedUser)
import RequestingUser exposing (RequestingUser)
import ResetToken exposing (ResetToken)
import UUID exposing (UUID)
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


searchDirectory : Host -> String -> (Result Error (List DirectoryUser) -> msg) -> Cmd msg
searchDirectory host query msg =
    get
        { endpoint = Endpoint.searchUsers host query
        , expect = expectJson msg (D.list DirectoryUser.decoder)
        }


getUser : Host -> UserId -> (Result Error Contact.ContactUser -> msg) -> Cmd msg
getUser host userId msg =
    get
        { endpoint = Endpoint.contact host userId
        , expect = expectJson msg Contact.userDecoder
        }


getUsersCount : Host -> (Result Error Int -> msg) -> Cmd msg
getUsersCount host msg =
    get
        { endpoint = Endpoint.usersCount host
        , expect = expectJson msg D.int
        }



-- current user


getCurrentUserDetails : Host -> (Result Error CurrentUser -> msg) -> Cmd msg
getCurrentUserDetails host msg =
    get
        { endpoint = Endpoint.user host
        , expect = expectJson msg CurrentUser.decoder
        }


putCurrentUserDetails : Host -> CurrentUser -> (Result Error () -> msg) -> Cmd msg
putCurrentUserDetails host userDetails msg =
    put
        { endpoint = Endpoint.user host
        , body = jsonBody <| CurrentUser.toValue userDetails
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



-- invites


postInvite : Host -> Email -> (Result Error () -> msg) -> Cmd msg
postInvite host email msg =
    post
        { endpoint = Endpoint.invites host
        , body = jsonBody <| Email.toValue email
        , expect = expectWhatever msg
        }



-- profile picture


uploadProfilePicture : CardDAVHost -> File -> (Result Error String -> msg) -> Cmd msg
uploadProfilePicture host file msg =
    post
        { endpoint = Endpoint.avatar host
        , body = multipartBody [ filePart "avatar" file ]
        , expect = expectString msg
        }



-- form


getForms : Host -> (Result Error (List Form) -> msg) -> Cmd msg
getForms host msg =
    get
        { endpoint = Endpoint.forms host
        , expect = expectJson msg (D.list Form.decoder)
        }


createForm : Host -> FormData -> (Result Error () -> msg) -> Cmd msg
createForm host formData msg =
    post
        { endpoint = Endpoint.forms host
        , body = jsonBody <| FormData.toValue formData

        -- jsonBody <|
        --     E.object
        --         [ ( "title", E.string title )
        --         , ( "message", E.string message )
        --         ]
        , expect = expectWhatever msg
        }


postFormAnswers : Host -> UUID -> FormAnswerData -> (Result Error () -> msg) -> Cmd msg
postFormAnswers host uuid answer msg =
    post
        { endpoint = Endpoint.formUUID host uuid
        , body = jsonBody <| FormAnswerData.toValue answer
        , expect = expectWhatever msg
        }


getFormByUUID : Host -> UUID -> (Result Error Form -> msg) -> Cmd msg
getFormByUUID host uuid msg =
    get
        { endpoint = Endpoint.formUUID host uuid
        , expect = expectJson msg Form.decoder
        }


getForm : Host -> FormId -> (Result Error Form -> msg) -> Cmd msg
getForm host id msg =
    get
        { endpoint = Endpoint.form host id
        , expect = expectJson msg Form.decoder
        }


putForm : Host -> FormId -> FormData -> (Result Error () -> msg) -> Cmd msg
putForm host id formData msg =
    put
        { endpoint = Endpoint.form host id
        , body = jsonBody <| FormData.toValue formData
        , expect = expectWhatever msg
        }


getFormAnswers : Host -> FormId -> (Result Error (List FormAnswer) -> msg) -> Cmd msg
getFormAnswers host id msg =
    get
        { endpoint = Endpoint.formAnswers host id
        , expect = expectJson msg <| D.list FormAnswer.decoder
        }


deleteForm : Host -> FormId -> (Result Error () -> msg) -> Cmd msg
deleteForm host id msg =
    delete
        { endpoint = Endpoint.form host id
        , body = emptyBody
        , expect = expectWhatever msg
        }



-- cards


getCard : Host -> Card.Id -> (Result Error Card -> msg) -> Cmd msg
getCard host id msg =
    get
        { endpoint = Endpoint.card host id
        , expect = expectJson msg Card.decoder
        }
