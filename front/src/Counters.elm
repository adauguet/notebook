module Counters exposing (Counters, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP


type alias Counters =
    { contactsCount : Int
    , sentRequestsCount : Int
    , receivedRequestsCount : Int
    }


decoder : Decoder Counters
decoder =
    D.succeed Counters
        |> DP.required "contacts_count" D.int
        |> DP.required "sent_requests_count" D.int
        |> DP.required "received_requests_count" D.int
