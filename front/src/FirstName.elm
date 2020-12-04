module FirstName exposing (Error(..), FirstName, encode, errorDescription, make, toString)

import Json.Encode as E exposing (Value)


type FirstName
    = FirstName String


type Error
    = Empty


errorDescription : String -> Error -> String
errorDescription firstNameMustNotBeEmpty error =
    case error of
        Empty ->
            firstNameMustNotBeEmpty


make : String -> Result Error FirstName
make string =
    if String.isEmpty string then
        Err Empty

    else
        Ok <| FirstName string


encode : FirstName -> Value
encode (FirstName firstName) =
    E.string firstName


toString : FirstName -> String
toString (FirstName firstName) =
    firstName
