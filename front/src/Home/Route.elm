module Home.Route exposing (Route(..), parser, toPieces)

import Card
import FormId exposing (FormId)
import Url.Parser exposing ((</>), Parser, int, map, oneOf, s, top)
import UserId exposing (UserId)


type Route
    = Contacts
    | SentRequests
    | ReceivedRequests
    | Profile
    | EditProfile
    | Contact UserId
    | Card Card.Id
    | Directory
    | Account
    | Invites
    | Forms
    | FormEdit FormId


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Contacts top
        , map SentRequests (s "requests" </> s "sent")
        , map ReceivedRequests (s "requests" </> s "received")
        , map Profile (s "profile")
        , map EditProfile (s "profile" </> s "edit")
        , map Contact (s "user" </> map UserId.new int)
        , map Card (s "card" </> map Card.make int)
        , map Directory (s "directory")
        , map Account (s "account")
        , map Invites (s "invites")
        , map Forms (s "forms")
        , map FormEdit (s "forms" </> map FormId.make int)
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

        Contact id ->
            [ "user", UserId.toString id ]

        Card id ->
            [ "card", Card.toString id ]

        Directory ->
            [ "directory" ]

        Account ->
            [ "account" ]

        Invites ->
            [ "invites" ]

        Forms ->
            [ "forms" ]

        FormEdit id ->
            [ "forms", FormId.toString id ]
