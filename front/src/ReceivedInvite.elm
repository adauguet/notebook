module ReceivedInvite exposing
    ( ReceivedInvite
    , ReceivedInviteId
    , Response(..)
    , decoder
    , receivedInviteIdDecoder
    , toValue
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type ReceivedInviteId
    = ReceivedInviteId Int


type alias ReceivedInvite =
    { id : ReceivedInviteId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , mResponse : Maybe Response
    }


type Response
    = Ignored
    | Accepted


decoder : Decoder ReceivedInvite
decoder =
    D.succeed ReceivedInvite
        |> DP.required "id" receivedInviteIdDecoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.hardcoded Nothing


toValue : ReceivedInviteId -> Value
toValue (ReceivedInviteId id) =
    E.int id


receivedInviteIdDecoder : Decoder ReceivedInviteId
receivedInviteIdDecoder =
    D.map ReceivedInviteId D.int
