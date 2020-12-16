module Counters exposing (Counters, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP


type alias Counters =
    { contactsCount : Int
    , sentInvitesCount : Int
    , receivedInvitesCount : Int
    }


decoder : Decoder Counters
decoder =
    D.succeed Counters
        |> DP.required "contacts_count" D.int
        |> DP.required "sent_invites_count" D.int
        |> DP.required "received_invites_count" D.int
