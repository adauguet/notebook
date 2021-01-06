module RequestingUser exposing
    ( RequestingUser
    , Response(..)
    , decoder
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import UserId exposing (UserId)


type alias RequestingUser =
    { id : UserId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , mResponse : Maybe Response
    }


type Response
    = Ignored
    | Accepted


decoder : Decoder RequestingUser
decoder =
    D.succeed RequestingUser
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.hardcoded Nothing
