module LastName exposing (LastName, encode, make)

import Json.Encode as E exposing (Value)


type LastName
    = LastName String


make : String -> Result String LastName
make string =
    if String.isEmpty string then
        Err "Last name must not be empty"

    else
        Ok <| LastName string


encode : LastName -> Value
encode (LastName lastName) =
    E.string lastName
