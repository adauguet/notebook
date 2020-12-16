module Address exposing
    ( Address
    , blank
    , decoder
    , format
    , isBlank
    , toValue
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)


type alias Address =
    { street : String
    , streetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    }


blank : Address
blank =
    Address "" "" "" "" ""


isBlank : Address -> Bool
isBlank =
    (==) blank


decoder : Decoder Address
decoder =
    D.succeed Address
        |> DP.required "street" D.string
        |> DP.required "street_line_2" D.string
        |> DP.required "postal_code" D.string
        |> DP.required "city" D.string
        |> DP.required "country" D.string


toValue : Address -> Value
toValue address =
    E.object
        [ ( "street", E.string address.street )
        , ( "street_line_2", E.string address.streetLine2 )
        , ( "postal_code", E.string address.postalCode )
        , ( "city", E.string address.city )
        , ( "country", E.string address.country )
        ]


format : Address -> String
format { street, streetLine2, postalCode, city, country } =
    [ street, streetLine2, postalCode, city, country ]
        |> List.filter ((/=) "")
        |> String.join " "
