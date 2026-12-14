module FamilyName exposing (Error(..), FamilyName, encode, errorDescription, make)

import Json.Encode as E exposing (Value)


type FamilyName
    = FamilyName String


type Error
    = Empty


errorDescription : String -> Error -> String
errorDescription familyNameMustNotBeEmpty error =
    case error of
        Empty ->
            familyNameMustNotBeEmpty


make : String -> Result Error FamilyName
make string =
    if String.isEmpty string then
        Err Empty

    else
        Ok <| FamilyName string


encode : FamilyName -> Value
encode (FamilyName familyName) =
    E.string familyName
