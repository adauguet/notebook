module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing ((</>), Parser, int, map, oneOf, s, top)
import UserId exposing (UserId)


type Route
    = Contacts
    | SentRequests
    | ReceivedRequests
    | Profile
    | Person UserId


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map SentRequests (s "requests" </> s "sent")
        , map ReceivedRequests (s "requests" </> s "received")
        , map Profile (s "profile")
        , map Person (s "user" </> map UserId.new int)
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Contacts ->
            []

        SentRequests ->
            [ "requests", "sent" ]

        ReceivedRequests ->
            [ "requests", "received" ]

        Profile ->
            [ "profile" ]

        Person id ->
            [ "user", UserId.toString id ]
