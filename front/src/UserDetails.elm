module UserDetails exposing (UserDetails, decoder, make, toValue)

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
    }


make : String -> String -> String -> String -> Result String UserDetails
make firstName lastName emailStr phoneNumber =
    case Email.make emailStr of
        Ok email ->
            Ok <| UserDetails firstName lastName [ email ] [ phoneNumber ]

        Err error ->
            Err <| "Could not make UserDetails: " ++ error


decoder : Decoder UserDetails
decoder =
    D.succeed UserDetails
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "emails" (D.list Email.decoder)
        |> DP.required "phone_numbers" (D.list D.string)


toValue : UserDetails -> Value
toValue details =
    E.object
        [ ( "first_name", E.string details.firstName )
        , ( "last_name", E.string details.lastName )
        , ( "emails", E.list Email.toValue details.emails )
        , ( "phone_numbers", E.list E.string details.phoneNumbers )
        ]
