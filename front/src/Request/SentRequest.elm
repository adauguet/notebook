module Request.SentRequest exposing (SentRequest, SentRequestId, Status(..), decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type SentRequestId
    = SentRequestId Int


type alias SentRequest =
    { id : SentRequestId
    , firstName : String
    , lastName : String
    , status : Status
    }


decoder : Decoder SentRequest
decoder =
    D.succeed SentRequest
        |> DP.required "id" (D.map SentRequestId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.custom statusDecoder


toValue : SentRequestId -> Value
toValue (SentRequestId id) =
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
        |> DP.required "sent_at" Posix.decoder
        |> DP.required "accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
