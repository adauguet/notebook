module Contact exposing (Contact, decoder)

import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)
import UserId exposing (UserId)


type alias Contact =
    { id : UserId
    , firstName : String
    , lastName : String
    , email : Maybe Email
    , phoneNumber : Maybe PhoneNumber
    }


decoder : Decoder Contact
decoder =
    D.succeed Contact
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "email" (D.maybe Email.decoder)
        |> DP.required "phone_number" (D.maybe PhoneNumber.decoder)
