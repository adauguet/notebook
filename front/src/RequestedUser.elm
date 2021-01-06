module RequestedUser exposing (RequestedUser, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import UserId exposing (UserId)


type alias RequestedUser =
    { id : UserId
    , firstName : String
    , lastName : String
    , sentAt : Posix
    }


decoder : Decoder RequestedUser
decoder =
    D.succeed RequestedUser
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "sent_at" Posix.decoder
