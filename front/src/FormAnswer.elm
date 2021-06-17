module FormAnswer exposing (FormAnswer, decoder, listToCSV)

import Address exposing (Address)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Situation exposing (Situation)
import Time exposing (Posix)
import Tokens exposing (FormAnswerTokens)


type alias FormAnswer =
    { situation : Situation
    , lastName : String
    , address : Address
    , createdAt : Posix
    }


decoder : Decoder FormAnswer
decoder =
    D.succeed FormAnswer
        |> DP.custom Situation.decoder
        |> DP.required "last_name" D.string
        |> DP.required "address" Address.decoder
        |> DP.required "created_at" Posix.decoder


listToCSV : FormAnswerTokens -> List FormAnswer -> String
listToCSV { givenName, lastName, street, streetLine2, postalCode, city, country, formatFirstNames } answers =
    let
        headers =
            [ givenName, lastName, street, streetLine2, postalCode, city, country ]
                |> String.join ","
    in
    (headers :: (answers |> List.map (toCSV formatFirstNames)))
        |> String.join "\n"


toCSV : (String -> String -> String) -> FormAnswer -> String
toCSV formatFirstNames answer =
    [ Situation.firstNames formatFirstNames answer.situation
    , answer.lastName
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
