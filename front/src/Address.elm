module Address exposing
    ( Address
    , decoder
    , empty
    , format
    , isEmpty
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


empty : Address
empty =
    Address "" "" "" "" ""


isEmpty : Address -> Bool
isEmpty =
    (==) empty


decoder : Decoder Address
decoder =
    D.succeed Address
        |> DP.required "street" D.string
        |> DP.required "street_line_2" D.string
        |> DP.required "postal_code" D.string
        |> DP.required "city" D.string
        |> DP.required "country" D.string


toValue : Address -> Value
toValue { street, streetLine2, postalCode, city, country } =
    E.object
        [ ( "street", E.string street )
        , ( "street_line_2", E.string streetLine2 )
        , ( "postal_code", E.string postalCode )
        , ( "city", E.string city )
        , ( "country", E.string country )
        ]


format : Address -> String
format { street, streetLine2, postalCode, city, country } =
    [ street, streetLine2, postalCode, city, country ]
        |> List.filter ((/=) "")
        |> String.join " "
