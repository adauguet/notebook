module ReceivedRequest exposing
    ( ReceivedRequest
    , ReceivedRequestId
    , Response(..)
    , decoder
    , receivedRequestIdDecoder
    , toValue
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type ReceivedRequestId
    = ReceivedRequestId Int


type alias ReceivedRequest =
    { id : ReceivedRequestId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , mResponse : Maybe Response
    }


type Response
    = Ignored
    | Accepted


decoder : Decoder ReceivedRequest
decoder =
    D.succeed ReceivedRequest
        |> DP.required "id" receivedRequestIdDecoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.hardcoded Nothing


toValue : ReceivedRequestId -> Value
toValue (ReceivedRequestId id) =
    E.int id


receivedRequestIdDecoder : Decoder ReceivedRequestId
receivedRequestIdDecoder =
    D.map ReceivedRequestId D.int
