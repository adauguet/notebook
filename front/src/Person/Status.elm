module Person.Status exposing (Status(..), decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)


type Status
    = None
    | SentInvite Posix
    | ReceivedInvite Posix
    | Connected


decoder : Decoder Status
decoder =
    D.succeed
        (\mSentAt mReceivedAt mAcceptedAt ->
            case ( mSentAt, mReceivedAt, mAcceptedAt ) of
                ( _, _, Just _ ) ->
                    D.succeed Connected

                ( Just sentAt, Nothing, Nothing ) ->
                    D.succeed <| SentInvite sentAt

                ( Nothing, Just receivedAt, Nothing ) ->
                    D.succeed <| ReceivedInvite receivedAt

                ( Nothing, Nothing, Nothing ) ->
                    D.succeed None

                ( Just _, Just _, Nothing ) ->
                    D.fail "Could not decode Person.Status: invite_sent_at and invite_received_at are not null."
        )
        |> DP.required "invite_sent_at" (D.maybe Posix.decoder)
        |> DP.required "invite_received_at" (D.maybe Posix.decoder)
        |> DP.required "invite_accepted_at" (D.maybe Posix.decoder)
        |> D.andThen identity
