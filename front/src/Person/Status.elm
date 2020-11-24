module Person.Status exposing (Status(..), decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)


type Status
    = None
    | SentRequest Posix
    | ReceivedRequest Posix
    | Connected


decoder : Decoder Status
decoder =
    D.succeed
        (\mSentAt mReceivedAt mAcceptedAt ->
            case ( mSentAt, mReceivedAt, mAcceptedAt ) of
                ( _, _, Just _ ) ->
                    D.succeed Connected

                ( Just sentAt, Nothing, Nothing ) ->
                    D.succeed <| SentRequest sentAt

                ( Nothing, Just receivedAt, Nothing ) ->
                    D.succeed <| ReceivedRequest receivedAt

                ( Nothing, Nothing, Nothing ) ->
                    D.succeed None

                ( Just _, Just _, Nothing ) ->
                    D.fail "Could not decode Person.Status: request_sent_at and request_received_at are not null."
        )
        |> DP.required "request_sent_at" (D.maybe Posix.decoder)
        |> DP.required "request_received_at" (D.maybe Posix.decoder)
        |> DP.required "request_accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
