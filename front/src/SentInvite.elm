module SentInvite exposing (SentInvite, SentInviteId, decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type SentInviteId
    = SentInviteId Int


type alias SentInvite =
    { id : SentInviteId
    , firstName : String
    , lastName : String
    , sentAt : Posix
    }


decoder : Decoder SentInvite
decoder =
    D.succeed SentInvite
        |> DP.required "id" (D.map SentInviteId D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "sent_at" Posix.decoder


toValue : SentInviteId -> Value
toValue (SentInviteId id) =
    E.int id
