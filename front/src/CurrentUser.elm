module CurrentUser exposing (CurrentUser, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP


type alias CurrentUser =
    { firstName : String
    , lastName : String
    }


decoder : Decoder CurrentUser
decoder =
    D.succeed CurrentUser
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
