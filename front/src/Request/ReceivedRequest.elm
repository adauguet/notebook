module Request.ReceivedRequest exposing (ReceivedRequest, ReceivedRequestId, Status(..), decoder, toValue)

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
    , status : Status
    }


decoder : Decoder ReceivedRequest
decoder =
    D.succeed ReceivedRequest
        |> DP.required "id" (D.map ReceivedRequestId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.custom statusDecoder


toValue : ReceivedRequestId -> Value
toValue (ReceivedRequestId id) =
    E.int id


type Status
    = Created Posix
    | Accepted
    | Denied


statusDecoder : Decoder Status
statusDecoder =
    D.succeed
        (\createdAt mAcceptedAt ->
            case mAcceptedAt of
                Just _ ->
                    D.succeed <| Accepted

                Nothing ->
                    D.succeed <| Created createdAt
        )
        |> DP.required "received_at" Posix.decoder
        |> DP.required "accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
