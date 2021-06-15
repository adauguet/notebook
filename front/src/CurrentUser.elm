module CurrentUser exposing (CurrentUser, Error, decoder, isEmpty, make, toValue)

import Address exposing (Address)
import Email exposing (Email)
import Json.Decode as D exposing (Decoder, list)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Json.Encode.Extra as E
import PhoneNumber exposing (PhoneNumber)
import Result.Extra as Result
import Validate exposing (with, withError)


type alias GivenName =
    String


type alias FamilyName =
    String


type alias CurrentUser =
    { prefix : Maybe String
    , givenName : GivenName
    , middleName : Maybe String
    , familyName : FamilyName
    , previousFamilyName : Maybe String
    , suffix : Maybe String
    , avatarURL : Maybe String
    , phoneNumbers : List PhoneNumber
    , emails : List Email
    , addresses : List Address
    }


type Error
    = Email
    | PhoneNumber


make : String -> String -> List String -> List String -> List Address -> Result (List Error) CurrentUser
make givenName familyName emailStrings phoneNumberStrings addresses =
    Ok CurrentUser
        |> with (Ok Nothing)
        |> with (Ok givenName)
        |> with (Ok Nothing)
        |> with (Ok familyName)
        |> with (Ok Nothing)
        |> with (Ok Nothing)
        |> with (Ok Nothing)
        |> withError (\_ -> PhoneNumber) (phoneNumbers_ phoneNumberStrings)
        |> withError (\_ -> Email) (emails_ emailStrings)
        |> with (Ok addresses)


emails_ : List String -> Result Email.Error (List Email)
emails_ list =
    list
        |> List.filter (String.isEmpty >> not)
        |> List.map Email.make
        |> Result.combine


phoneNumbers_ : List String -> Result PhoneNumber.Error (List PhoneNumber)
phoneNumbers_ list =
    list
        |> List.filter (String.isEmpty >> not)
        |> List.map PhoneNumber.validate
        |> Result.combine


isEmpty : CurrentUser -> Bool
isEmpty details =
    List.isEmpty details.emails
        && List.isEmpty details.phoneNumbers
        && List.isEmpty details.addresses


decoder : Decoder CurrentUser
decoder =
    D.succeed CurrentUser
        |> DP.required "prefix" D.maybeString
        |> DP.required "given_name" D.string
        |> DP.required "middle_name" D.maybeString
        |> DP.required "family_name" D.string
        |> DP.required "previous_family_name" D.maybeString
        |> DP.required "suffix" D.maybeString
        |> DP.required "avatar_url" (D.nullable D.string)
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "addresses" (D.list Address.decoder)


toValue : CurrentUser -> Value
toValue { prefix, givenName, middleName, familyName, previousFamilyName, suffix, avatarURL, phoneNumbers, emails, addresses } =
    E.object
        [ ( "prefix", E.maybeString prefix )
        , ( "given_name", E.string givenName )
        , ( "middle_name", E.maybeString middleName )
        , ( "family_name", E.string familyName )
        , ( "previous_family_name", E.maybeString previousFamilyName )
        , ( "suffix", E.maybeString suffix )
        , ( "avatar_url", E.maybeString avatarURL )
        , ( "phone_numbers", E.list PhoneNumber.toValue phoneNumbers )
        , ( "emails", E.list Email.toValue emails )
        , ( "addresses", E.list Address.toValue addresses )
        ]
