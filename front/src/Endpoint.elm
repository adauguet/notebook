module Endpoint exposing
    ( Endpoint(..)
    , account
    , contact
    , contacts
    , delete
    , forgot
    , get
    , login
    , post
    , put
    , requests
    , requestsAccept
    , requestsDeny
    , requestsReceived
    , requestsSend
    , reset
    , searchUsers
    , user
    , users
    , verify
    )

import Contact
import Host exposing (Host, raw)
import Http exposing (Body, Expect, emptyBody)
import Url.Builder exposing (QueryParameter, crossOrigin, string)
import User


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


searchUsers : Host -> String -> Endpoint
searchUsers host query =
    url host [ "users", "search" ] [ string "query" query ]


users : Host -> User.Id -> Endpoint
users host userId =
    url host [ "users", User.toString userId ] []


requests : Host -> Endpoint
requests host =
    url host [ "requests" ] []


requestsSend : Host -> Endpoint
requestsSend host =
    url host [ "requests", "sent" ] []


requestsReceived : Host -> Endpoint
requestsReceived host =
    url host [ "requests", "received" ] []


requestsAccept : Host -> Endpoint
requestsAccept host =
    url host [ "requests", "accept" ] []


requestsDeny : Host -> Endpoint
requestsDeny host =
    url host [ "requests", "deny" ] []


contacts : Host -> Endpoint
contacts host =
    url host [ "contacts" ] []


contact : Host -> Contact.Id -> Endpoint
contact host contactId =
    url host [ "contacts", Contact.toString contactId ] []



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
