module Contact exposing (Contact, Id, decoder, toString)

import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)


type Id
    = Id Int


toString : Id -> String
toString (Id id) =
    String.fromInt id


type alias Contact =
    { id : Id
    , firstName : String
    , lastName : String
    , email : Maybe Email
    , phoneNumber : Maybe PhoneNumber
    }


decoder : Decoder Contact
decoder =
    D.succeed Contact
        |> DP.required "id" (D.map Id D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "email" (D.maybe Email.decoder)
        |> DP.required "phone_number" (D.maybe PhoneNumber.decoder)
