module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing ((</>), Parser, map, oneOf, s, top)


type Route
    = Search
    | Requests
    | Delete
    | RequestsReceived
    | Contacts


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map Search (s "search")
        , map Requests (s "requests")
        , map Delete (s "delete")
        , map RequestsReceived (s "requests" </> s "received")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Contacts ->
            []

        Search ->
            [ "search" ]

        Requests ->
            [ "requests" ]

        Delete ->
            [ "delete" ]

        RequestsReceived ->
            [ "requests", "received" ]
