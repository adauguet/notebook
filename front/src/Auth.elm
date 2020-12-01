module Auth exposing
    ( Auth
    , Error(..)
    , encode
    , make
    )

import Email exposing (Email)
import Json.Encode as E exposing (Value)
import Password exposing (Password)


type alias Auth =
    { email : Email
    , password : Password
    }


encode : Auth -> Value
encode { email, password } =
    E.object
        [ ( "email", Email.toValue email )
        , ( "password", Password.encode password )
        ]


type Error
    = InvalidEmail
    | PasswordError Password.Error


make : String -> String -> Result Error Auth
make emailString passwordString =
    case Email.make emailString of
        Ok email ->
            case Password.make (Email.raw email) passwordString of
                Ok password ->
                    Ok <| Auth email password

                Err error ->
                    Err <| PasswordError error

        Err _ ->
            Err InvalidEmail
