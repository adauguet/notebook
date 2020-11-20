module UserDetails exposing (UserDetails, decoder, isEmpty, make, toValue)

import Address exposing (Address)
import Email exposing (Email)
import FirstName exposing (FirstName)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import LastName exposing (LastName)
import PhoneNumber exposing (PhoneNumber)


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
    }


make : String -> String -> List String -> List String -> List Address -> Result String UserDetails
make firstName lastName emailStrings phoneNumberStrings addresses =
    let
        filteredEmails =
            List.filter (String.isEmpty >> not) emailStrings

        filteredPhoneNumbers =
            List.filter (String.isEmpty >> not) phoneNumberStrings
    in
    case ( partition (List.map Email.make filteredEmails), partition (List.map PhoneNumber.make filteredPhoneNumbers) ) of
        ( ( emails, [] ), ( phoneNumbers, [] ) ) ->
            Ok <| UserDetails firstName lastName emails phoneNumbers addresses

        ( ( _, errors1 ), ( _, errors2 ) ) ->
            Err <| "Could not make UserDetails: " ++ String.join ", " (errors1 ++ errors2)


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


toValue : UserDetails -> Value
toValue details =
    E.object
        [ ( "first_name", E.string details.firstName )
        , ( "last_name", E.string details.lastName )
        , ( "emails", E.list Email.toValue details.emails )
        , ( "phone_numbers", E.list PhoneNumber.toValue details.phoneNumbers )
        , ( "addresses", E.list Address.toValue details.addresses )
        ]



-- helpers


partition : List (Result e a) -> ( List a, List e )
partition rs =
    List.foldr
        (\r ( succ, err ) ->
            case r of
                Ok v ->
                    ( v :: succ, err )

                Err v ->
                    ( succ, v :: err )
        )
        ( [], [] )
        rs
