module CardData exposing (CardData, decoder, toValue)

import Address exposing (Address)
import Element exposing (DeviceClass(..))
import Email exposing (Email)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import PhoneNumber exposing (PhoneNumber)


type alias CardData =
    { prefix : String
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
    }


decoder : Decoder CardData
decoder =
    D.succeed CardData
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


toValue : CardData -> Value
toValue { prefix, givenName, middleName, familyName, previousFamilyName, suffix, nickname, phoneNumbers, emails, addresses, note } =
    E.object
        [ ( "prefix", E.string prefix )
        , ( "given_name", E.string givenName )
        , ( "middle_name", E.string middleName )
        , ( "family_name", E.string familyName )
        , ( "previous_family_name", E.string previousFamilyName )
        , ( "suffix", E.string suffix )
        , ( "nickname", E.string nickname )
        , ( "phone_numbers", E.list PhoneNumber.toValue phoneNumbers )
        , ( "emails", E.list Email.toValue emails )
        , ( "addresses", E.list Address.toValue addresses )
        , ( "note", E.string note )
        ]
