module ReceivedInvite exposing (ReceivedInvite, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)


type alias ReceivedInvite =
    { receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


decoder : Decoder ReceivedInvite
decoder =
    D.succeed ReceivedInvite
        |> DP.required "received_at" Posix.decoder
        |> DP.required "ignored_at" (D.maybe Posix.decoder)
