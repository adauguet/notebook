module Person exposing (Person(..), decoder)

import Json.Decode as D exposing (Decoder)
import User exposing (User)
import UserDetails exposing (UserDetails)


type Person
    = UserDetails UserDetails
    | User User


decoder : Decoder Person
decoder =
    D.oneOf
        [ D.map UserDetails UserDetails.decoder
        , D.map User User.decoder
        ]
