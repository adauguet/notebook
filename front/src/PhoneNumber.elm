module PhoneNumber exposing (PhoneNumber, decoder, make, raw, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)


type PhoneNumber
    = PhoneNumber String


raw : PhoneNumber -> String
raw (PhoneNumber phoneNumber) =
    phoneNumber


make : String -> Result String PhoneNumber
make string =
    if String.isEmpty string then
        Err "Phone number is empty"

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
