module PhoneNumber exposing
    ( Error(..)
    , PhoneNumber
    , decoder
    , isCharValid
    , make
    , raw
    , toValue
    )

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)


type PhoneNumber
    = PhoneNumber String


raw : PhoneNumber -> String
raw (PhoneNumber phoneNumber) =
    phoneNumber


type Error
    = IsEmpty


make : String -> Result Error PhoneNumber
make string =
    if String.isEmpty string then
        Err IsEmpty

    else
        Ok <| PhoneNumber string


decoder : Decoder PhoneNumber
decoder =
    D.string
        |> D.andThen
            (\string ->
                if String.isEmpty string then
                    D.fail "Could not decode empty phone number"

                else
                    D.succeed <| PhoneNumber string
            )


toValue : PhoneNumber -> Value
toValue (PhoneNumber phoneNumber) =
    E.string phoneNumber


isCharValid : Char -> Bool
isCharValid char =
    Char.isDigit char || List.member char [ ' ', '+', '(', ')' ]
