module RequestSent exposing (RequestSent, RequestSentId, Status(..), decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type RequestSentId
    = RequestSentId Int


type alias RequestSent =
    { id : RequestSentId
    , firstName : String
    , lastName : String
    , status : Status
    }


decoder : Decoder RequestSent
decoder =
    D.succeed RequestSent
        |> DP.required "id" (D.map RequestSentId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.custom statusDecoder


toValue : RequestSentId -> Value
toValue (RequestSentId id) =
    E.int id


type Status
    = Created Posix
    | Accepted Posix


statusDecoder : Decoder Status
statusDecoder =
    D.succeed
        (\createdAt mAcceptedAt ->
            case mAcceptedAt of
                Just acceptedAt ->
                    D.succeed <| Accepted acceptedAt

                Nothing ->
                    D.succeed <| Created createdAt
        )
        |> DP.required "created_at" Posix.decoder
        |> DP.required "accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
