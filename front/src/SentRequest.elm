module SentRequest exposing (SentRequest, SentRequestId, decoder, toValue)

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
    , sentAt : Posix
    }


decoder : Decoder SentRequest
decoder =
    D.succeed SentRequest
        |> DP.required "id" (D.map SentRequestId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "sent_at" Posix.decoder


toValue : SentRequestId -> Value
toValue (SentRequestId id) =
    E.int id
