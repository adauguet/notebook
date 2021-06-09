module GivenName exposing (Error(..), GivenName, encode, errorDescription, make)

import Json.Encode as E exposing (Value)


type GivenName
    = GivenName String


type Error
    = Empty


errorDescription : String -> Error -> String
errorDescription givenNameMustNotBeEmpty error =
    case error of
        Empty ->
            givenNameMustNotBeEmpty


make : String -> Result Error GivenName
make string =
    if String.isEmpty string then
        Err Empty

    else
        Ok <| GivenName string


encode : GivenName -> Value
encode (GivenName string) =
    E.string string
