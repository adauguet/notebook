module ContactDetails exposing (ContactDetails, decoder)

import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)


type alias ContactDetails =
    { firstName : String
    , lastName : String
    , emails : List Email
    , phoneNumbers : List PhoneNumber
    }


decoder : Decoder ContactDetails
decoder =
    D.succeed ContactDetails
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
