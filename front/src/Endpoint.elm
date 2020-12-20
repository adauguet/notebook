module Endpoint exposing
    ( Endpoint(..)
    , acceptInvite
    , account
    , contact
    , contacts
    , counters
    , delete
    , forgot
    , get
    , ignoreInvite
    , invites
    , login
    , post
    , put
    , receivedInvites
    , reset
    , searchUsers
    , searchUsers_
    , sentInvites
    , user
    , users
    , verify
    )

import Host exposing (Host, raw)
import Http exposing (Body, Expect, emptyBody)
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


searchUsers_ : Host -> String -> Endpoint
searchUsers_ host query =
    url host [ "users", "search_" ] [ string "query" query ]


users : Host -> UserId -> Endpoint
users host userId =
    url host [ "users", UserId.toString userId ] []


invites : Host -> Endpoint
invites host =
    url host [ "invites" ] []


sentInvites : Host -> Endpoint
sentInvites host =
    url host [ "invites", "sent" ] []


receivedInvites : Host -> Endpoint
receivedInvites host =
    url host [ "invites", "received" ] []


acceptInvite : Host -> Endpoint
acceptInvite host =
    url host [ "invites", "accept" ] []


ignoreInvite : Host -> Endpoint
ignoreInvite host =
    url host [ "invites", "ignore" ] []


contacts : Host -> Endpoint
contacts host =
    url host [ "contacts" ] []


contact : Host -> UserId -> Endpoint
contact host contactId =
    url host [ "contacts", UserId.toString contactId ] []



-- helpers


url : Host -> List String -> List QueryParameter -> Endpoint
url host pathComponents queryParams =
    crossOrigin (Host.raw host) pathComponents queryParams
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
