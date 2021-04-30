module Contact exposing (Contact, decoder)

import Address exposing (Address)
import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)
import UserId exposing (UserId)


type alias Contact =
    { id : UserId
    , firstName : String
    , lastName : String
    , emails : List Email
    , phoneNumbers : List PhoneNumber
    , addresses : List Address
    , avatarURL : Maybe String
    }


decoder : Decoder Contact
decoder =
    D.succeed Contact
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
        |> DP.required "addresses" (D.list Address.decoder)
        |> DP.required "avatar_url" (D.nullable D.string)
