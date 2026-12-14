module Card exposing (Card, Id, decoder, make, toString)

import Address exposing (Address)
import Element exposing (DeviceClass(..))
import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)


type Id
    = Id Int


make : Int -> Id
make =
    Id


toString : Id -> String
toString (Id int) =
    String.fromInt int


type alias Card =
    { id : Id
    , prefix : String
    , givenName : String
    , middleName : String
    , familyName : String
    , previousFamilyName : String
    , suffix : String
    , nickname : String
    , phoneNumbers : List PhoneNumber
    , emails : List Email
    , addresses : List Address
    , note : String
    , imageURL : Maybe String
    }


decoder : Decoder Card
decoder =
    D.succeed Card
        |> DP.required "id" (D.map make D.int)
        |> DP.required "prefix" D.string
        |> DP.required "given_name" D.string
        |> DP.required "middle_name" D.string
        |> DP.required "family_name" D.string
        |> DP.required "previous_family_name" D.string
        |> DP.required "suffix" D.string
        |> DP.required "nickname" D.string
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "addresses" (D.list Address.decoder)
        |> DP.required "note" D.string
        |> DP.required "image_url" D.maybeString
