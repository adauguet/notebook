module DirectoryUser exposing (DirectoryUser, Status(..), decoder)

import Contact exposing (Contact)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import ReceivedInvite exposing (ReceivedInvite)
import Time exposing (Posix)
import User exposing (User)
import UserId exposing (UserId)


type alias DirectoryUser =
    { id : UserId
    , firstName : String
    , lastName : String
    , status : Status
    }


decoder : Decoder DirectoryUser
decoder =
    D.succeed DirectoryUser
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.custom statusDecoder


type Status
    = User
    | Invited (Maybe Posix)
    | Inviting (Maybe ReceivedInvite)
    | Contact (Maybe Posix)
    | Ignored


statusDecoder : Decoder Status
statusDecoder =
    D.oneOf
        [ D.map (Just >> Invited) <| D.at [ "sent_invite", "sent_at" ] Posix.decoder
        , D.map (Just >> Inviting) <| D.field "received_invite" ReceivedInvite.decoder
        , D.map (Just >> Contact) <| D.field "since" Posix.decoder
        , D.succeed User
        ]
