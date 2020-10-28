module Auth exposing
    ( Auth
    , encode
    )

import Email_ exposing (Email)
import Json.Encode as E exposing (Value)
import Password exposing (Password)


type alias Auth =
    { email : Email
    , password : Password
    }


encode : Auth -> Value
encode { email, password } =
    E.object
        [ ( "email", Email_.encode email )
        , ( "password", Password.encode password )
        ]
