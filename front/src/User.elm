module User exposing (User, decoder)

import Json.Decode as D exposing (Decoder)


type alias User =
    { firstName : String
    , lastName : String
    }


decoder : Decoder User
decoder =
    D.map2 User
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)
