module RequestReceived exposing (RequestReceived, RequestReceivedId, Status(..), decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type RequestReceivedId
    = RequestReceivedId Int


type alias RequestReceived =
    { id : RequestReceivedId
    , firstName : String
    , lastName : String
    , status : Status
    }


decoder : Decoder RequestReceived
decoder =
    D.succeed RequestReceived
        |> DP.required "id" (D.map RequestReceivedId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.custom statusDecoder


toValue : RequestReceivedId -> Value
toValue (RequestReceivedId id) =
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
        |> DP.required "created_at" Posix.decoder
        |> DP.required "accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
