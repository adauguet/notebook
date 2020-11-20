module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing ((</>), Parser, int, map, oneOf, s, top)
import User exposing (Id(..))


type Route
    = Contacts
    | RequestsSent
    | RequestsReceived
    | Profile


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map RequestsSent (s "requests" </> s "sent")
        , map RequestsReceived (s "requests" </> s "received")
        , map Profile (s "profile")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Contacts ->
            []

        RequestsSent ->
            [ "requests", "sent" ]

        RequestsReceived ->
            [ "requests", "received" ]

        Profile ->
            [ "profile" ]
