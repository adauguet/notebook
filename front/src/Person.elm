module Person exposing (Person(..), ReceivedInvite, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import ReceivedInvite exposing (ReceivedInvite, ReceivedInviteId, receivedInviteIdDecoder)
import SentInvite exposing (SentInvite)
import Time exposing (Posix)
import User exposing (User)
import UserDetails exposing (UserDetails)


type Person
    = User User
    | Contact UserDetails
    | AskedUser SentInvite
    | AskingUser ReceivedInvite


decoder : Decoder Person
decoder =
    D.oneOf
        [ D.map AskingUser receivedInviteDecoder
        , D.map AskedUser SentInvite.decoder
        , D.map Contact UserDetails.decoder
        , D.map User User.decoder
        ]


type alias ReceivedInvite =
    { id : ReceivedInviteId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


receivedInviteDecoder : Decoder ReceivedInvite
receivedInviteDecoder =
    D.succeed ReceivedInvite
        |> DP.required "id" receivedInviteIdDecoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.required "denied_at" (D.maybe Posix.decoder)
