module Home.Route exposing (Route(..), parser, toPieces)

import Url.Parser exposing ((</>), Parser, int, map, oneOf, s, top)
import UserId exposing (UserId)


type Route
    = Contacts
    | SentInvites
    | ReceivedInvites
    | Profile
    | EditProfile
    | Person UserId
    | Directory
    | Account


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map SentInvites (s "invites" </> s "sent")
        , map ReceivedInvites (s "invites" </> s "received")
        , map Profile (s "profile")
        , map EditProfile (s "profile" </> s "edit")
        , map Person (s "user" </> map UserId.new int)
        , map Directory (s "directory")
        , map Account (s "account")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Contacts ->
            []

        SentInvites ->
            [ "invites", "sent" ]

        ReceivedInvites ->
            [ "invites", "received" ]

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
