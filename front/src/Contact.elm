module Contact exposing (Contact(..), ContactUser, decoder, userDecoder)

import Address exposing (Address)
import Card exposing (Card)
import Element exposing (DeviceClass(..))
import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import PhoneNumber exposing (PhoneNumber)
import UserId exposing (UserId)


type Contact
    = ContactUser_ ContactUser
    | ContactCard Card


decoder : Decoder Contact
decoder =
    D.oneOf
        [ D.map ContactUser_ <| D.at [ "user" ] userDecoder
        , D.map ContactCard <| D.at [ "card" ] Card.decoder
        ]


type alias ContactUser =
    { id : UserId
    , prefix : Maybe String
    , givenName : String
    , middleName : Maybe String
    , familyName : String
    , previousFamilyName : Maybe String
    , suffix : Maybe String
    , avatarURL : Maybe String
    , phoneNumbers : List PhoneNumber
    , emails : List Email
    , addresses : List Address
    }


userDecoder : Decoder ContactUser
userDecoder =
    D.succeed ContactUser
        |> DP.required "id" UserId.decoder
        |> DP.required "prefix" D.maybeString
        |> DP.required "given_name" D.string
        |> DP.required "middle_name" D.maybeString
        |> DP.required "family_name" D.string
        |> DP.required "previous_family_name" D.maybeString
        |> DP.required "suffix" D.maybeString
        |> DP.required "avatar_url" D.maybeString
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "addresses" (D.list Address.decoder)
