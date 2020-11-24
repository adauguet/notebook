module User exposing (User, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import UserId exposing (UserId)


type alias User =
    { id : UserId
    , firstName : String
    , lastName : String
    }


decoder : Decoder User
decoder =
    D.succeed User
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
