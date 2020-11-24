module FirstName exposing (FirstName, encode, make, toString)

import Json.Encode as E exposing (Value)


type FirstName
    = FirstName String


make : String -> Result String FirstName
make string =
    if String.isEmpty string then
        Err "First name must not be empty"

    else
        Ok <| FirstName string


encode : FirstName -> Value
encode (FirstName firstName) =
    E.string firstName


toString : FirstName -> String
toString (FirstName firstName) =
    firstName
