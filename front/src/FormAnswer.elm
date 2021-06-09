module FormAnswer exposing (FormAnswer, decoder, listToCSV, toValue)

import Address exposing (Address)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)


type alias FormAnswer =
    { name : String
    , address : Address
    }


toValue : FormAnswer -> Value
toValue answer =
    E.object
        [ ( "name", E.string answer.name )
        , ( "address", Address.toValue answer.address )
        ]


decoder : Decoder FormAnswer
decoder =
    D.succeed FormAnswer
        |> DP.required "name" D.string
        |> DP.required "address" Address.decoder


listToCSV : List FormAnswer -> String
listToCSV answers =
    let
        headers =
            [ "Nom"
            , "Adresse"
            , "Adresse ligne 2"
            , "Code postal"
            , "Ville"
            , "Pays"
            ]
                |> String.join ","
    in
    (headers :: (answers |> List.map toCSV))
        |> String.join "\n"


toCSV : FormAnswer -> String
toCSV answer =
    [ answer.name
    , answer.address.street
    , answer.address.streetLine2
    , answer.address.postalCode
    , answer.address.city
    , answer.address.country
    ]
        |> List.map escape
        |> String.join ","


escape : String -> String
escape string =
    "\"" ++ string ++ "\""
