module LastName exposing (Error(..), LastName, encode, errorDescription, make, toString)

import Json.Encode as E exposing (Value)


type LastName
    = LastName String


type Error
    = Empty


errorDescription : String -> Error -> String
errorDescription lastNameMustNotBeEmpty error =
    case error of
        Empty ->
            lastNameMustNotBeEmpty


make : String -> Result Error LastName
make string =
    if String.isEmpty string then
        Err Empty

    else
        Ok <| LastName string


encode : LastName -> Value
encode (LastName lastName) =
    E.string lastName


toString : LastName -> String
toString (LastName lastName) =
    lastName
