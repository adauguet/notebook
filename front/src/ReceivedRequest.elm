module ReceivedRequest exposing (ReceivedRequest, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)


type alias ReceivedRequest =
    { receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


decoder : Decoder ReceivedRequest
decoder =
    D.succeed ReceivedRequest
        |> DP.required "received_at" Posix.decoder
        |> DP.required "ignored_at" (D.maybe Posix.decoder)
