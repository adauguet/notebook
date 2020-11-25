port module Password exposing
    ( Error(..)
    , Password
    , encode
    , hash
    , hashed
    , make
    , subscription
    )

import Json.Encode as E exposing (Value)


port hash_ : E.Value -> Cmd msg


hash : String -> String -> Cmd msg
hash email string =
    E.object
        [ ( "password", E.string string )
        , ( "salt", E.string (email ++ "UQZbWhg2FFJ7da9e") )
        ]
        |> hash_


make : String -> String -> Result Error (Cmd msg)
make email password =
    let
        minimumLength =
            20
    in
    if String.length password >= minimumLength then
        Ok <| hash email password

    else
        Err <| PasswordIsLessThan minimumLength


type Error
    = PasswordsDoNotMatch
    | PasswordIsLessThan Int


port hashed : (String -> msg) -> Sub msg


subscription : (Password -> msg) -> Sub msg
subscription msg =
    hashed (Password >> msg)


type Password
    = Password String


encode : Password -> Value
encode (Password password) =
    E.string password
