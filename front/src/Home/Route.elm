module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing (Parser, map, oneOf, s, top)


type Route
    = Top
    | Search
    | Requests
    | Delete


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Top top
        , map Search (s "search")
        , map Requests (s "requests")
        , map Delete (s "delete")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Top ->
            []

        Search ->
            [ "search" ]

        Requests ->
            [ "requests" ]

        Delete ->
            [ "delete" ]
