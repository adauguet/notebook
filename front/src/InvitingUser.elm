module InvitingUser exposing
    ( InvitingUser
    , Response(..)
    , decoder
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import UserId exposing (UserId)


type alias InvitingUser =
    { id : UserId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , mResponse : Maybe Response
    }


type Response
    = Ignored
    | Accepted


decoder : Decoder InvitingUser
decoder =
    D.succeed InvitingUser
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.hardcoded Nothing
