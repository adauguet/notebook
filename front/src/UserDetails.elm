module UserDetails exposing (Error, UserDetails, decoder, isEmpty, make, toValue)

import Address exposing (Address)
import Email exposing (Email)
import FirstName exposing (FirstName)
import Json.Decode as D exposing (Decoder, list)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import LastName exposing (LastName)
import PhoneNumber exposing (PhoneNumber)
import Result.Extra as Result
import Validate exposing (with, withError)


type alias FirstName =
    String


type alias LastName =
    String


type alias UserDetails =
    { firstName : FirstName
    , lastName : LastName
    , emails : List Email
    , phoneNumbers : List PhoneNumber
    , addresses : List Address
    , avatarURL : Maybe String
    }


type Error
    = Email
    | PhoneNumber


make : String -> String -> List String -> List String -> List Address -> Result (List Error) UserDetails
make firstName lastName emailStrings phoneNumberStrings addresses =
    Ok UserDetails
        |> with (Ok firstName)
        |> with (Ok lastName)
        |> withError (\_ -> Email) (emails_ emailStrings)
        |> withError (\_ -> PhoneNumber) (phoneNumbers_ phoneNumberStrings)
        |> with (Ok addresses)
        |> with (Ok Nothing)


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


isEmpty : UserDetails -> Bool
isEmpty details =
    List.isEmpty details.emails
        && List.isEmpty details.phoneNumbers
        && List.isEmpty details.addresses


decoder : Decoder UserDetails
decoder =
    D.succeed UserDetails
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "phone_numbers" (D.list PhoneNumber.decoder)
        |> DP.required "addresses" (D.list Address.decoder)
        |> DP.required "avatar_url" (D.nullable D.string)


toValue : UserDetails -> Value
toValue details =
    E.object
        [ ( "first_name", E.string details.firstName )
        , ( "last_name", E.string details.lastName )
        , ( "emails", E.list Email.toValue details.emails )
        , ( "phone_numbers", E.list PhoneNumber.toValue details.phoneNumbers )
        , ( "addresses", E.list Address.toValue details.addresses )
        , ( "avatar_url"
          , case details.avatarURL of
                Just url ->
                    E.string url

                Nothing ->
                    E.null
          )
        ]
