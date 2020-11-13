module Contact exposing (Contact, Id, decoder)

import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)


type alias Id =
    Int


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
        |> DP.required "id" D.int
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "email" (D.maybe Email.decoder)
        |> DP.required "phone_number" (D.maybe PhoneNumber.decoder)
