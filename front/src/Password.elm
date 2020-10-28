module Password exposing (Password, encode, make, raw)

import Json.Encode as E exposing (Value)


type Password
    = Password String


make : String -> Result String Password
make string =
    if String.length string >= 20 then
        Ok <| Password string

    else
        Err "Password must be at least 20 characters long."


raw : Password -> String
raw (Password password) =
    password


encode : Password -> Value
encode =
    raw >> E.string
