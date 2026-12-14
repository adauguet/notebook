module Endpoint exposing
    ( Endpoint(..)
    , acceptRequest
    , account
    , avatar
    , card
    , contact
    , contacts
    , counters
    , delete
    , forgot
    , form
    , formAnswers
    , formUUID
    , forms
    , get
    , ignoreRequest
    , invites
    , login
    , post
    , put
    , receivedRequests
    , requests
    , reset
    , searchUsers
    , sentRequests
    , user
    , users
    , usersCount
    , verify
    )

import Card
import CardDAVHost exposing (CardDAVHost)
import FormId exposing (FormId)
import Host exposing (Host)
import Http exposing (Body, Expect, emptyBody)
import UUID exposing (UUID)
import Url.Builder exposing (QueryParameter, crossOrigin, string)
import UserId exposing (UserId)


type Endpoint
    = Endpoint String


account : Host -> Endpoint
account host =
    url host [ "account" ] []


verify : Host -> Endpoint
verify host =
    url host [ "account", "verify" ] []


login : Host -> Endpoint
login host =
    url host [ "login" ] []


forgot : Host -> Endpoint
forgot host =
    url host [ "login", "forgot" ] []


reset : Host -> Endpoint
reset host =
    url host [ "login", "reset" ] []


user : Host -> Endpoint
user host =
    url host [ "user" ] []


counters : Host -> Endpoint
counters host =
    url host [ "user", "counters" ] []


searchUsers : Host -> String -> Endpoint
searchUsers host query =
    url host [ "users", "search" ] [ string "query" query ]


users : Host -> UserId -> Endpoint
users host userId =
    url host [ "users", UserId.toString userId ] []


usersCount : Host -> Endpoint
usersCount host =
    url host [ "users", "count" ] []


requests : Host -> Endpoint
requests host =
    url host [ "requests" ] []


sentRequests : Host -> Endpoint
sentRequests host =
    url host [ "requests", "sent" ] []


receivedRequests : Host -> Endpoint
receivedRequests host =
    url host [ "requests", "received" ] []


acceptRequest : Host -> Endpoint
acceptRequest host =
    url host [ "requests", "accept" ] []


ignoreRequest : Host -> Endpoint
ignoreRequest host =
    url host [ "requests", "ignore" ] []


contacts : Host -> Endpoint
contacts host =
    url host [ "contacts" ] []


contact : Host -> UserId -> Endpoint
contact host id =
    url host [ "contacts", UserId.toString id ] []


card : Host -> Card.Id -> Endpoint
card host id =
    url host [ "cards", Card.toString id ] []


invites : Host -> Endpoint
invites host =
    url host [ "invites" ] []


avatar : CardDAVHost -> Endpoint
avatar host =
    url_ host [ "avatar" ] []


formUUID : Host -> UUID -> Endpoint
formUUID host uuid =
    url host [ "form", UUID.toString uuid ] []


form : Host -> FormId -> Endpoint
form host id =
    url host [ "forms", FormId.toString id ] []


forms : Host -> Endpoint
forms host =
    url host [ "forms" ] []


formAnswers : Host -> FormId -> Endpoint
formAnswers host id =
    url host [ "forms", FormId.toString id, "answers" ] []



-- helpers


url : Host -> List String -> List QueryParameter -> Endpoint
url host pathComponents queryParams =
    crossOrigin (Host.raw host) pathComponents queryParams
        |> Endpoint


url_ : CardDAVHost -> List String -> List QueryParameter -> Endpoint
url_ host pathComponents queryParams =
    crossOrigin (CardDAVHost.raw host) pathComponents queryParams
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


put : { endpoint : Endpoint, body : Body, expect : Expect msg } -> Cmd msg
put { endpoint, body, expect } =
    Http.riskyRequest
        { method = "PUT"
        , headers = []
        , url = unwrap endpoint
        , body = body
        , expect = expect
        , timeout = Nothing
        , tracker = Nothing
        }
