module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing ((</>), Parser, int, map, oneOf, s, top)
import UserId exposing (UserId)


type Route
    = Contacts
    | SentRequests
    | ReceivedRequests
    | Profile
    | EditProfile
    | Person UserId
    | Directory
    | Account
    | Invites


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map SentRequests (s "requests" </> s "sent")
        , map ReceivedRequests (s "requests" </> s "received")
        , map Profile (s "profile")
        , map EditProfile (s "profile" </> s "edit")
        , map Person (s "user" </> map UserId.new int)
        , map Directory (s "directory")
        , map Account (s "account")
        , map Invites (s "invites")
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

        EditProfile ->
            [ "profile", "edit" ]

        Person id ->
            [ "user", UserId.toString id ]

        Directory ->
            [ "directory" ]

        Account ->
            [ "account" ]

        Invites ->
            [ "invites" ]
