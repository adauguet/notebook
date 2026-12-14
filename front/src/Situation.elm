module Situation exposing (Error(..), Situation(..), decoder, firstNames, make)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP


type Situation
    = Single String
    | Couple String String


type Error
    = FirstNameIsEmpty


make : String -> String -> Result Error Situation
make firstName1 firstName2 =
    if String.isEmpty firstName1 then
        Err FirstNameIsEmpty

    else if String.isEmpty firstName2 then
        Ok <| Single firstName1

    else
        Ok <| Couple firstName1 firstName2


decoder : Decoder Situation
decoder =
    D.oneOf
        [ D.succeed Single
            |> DP.required "first_name" D.string
        , D.succeed Couple
            |> DP.required "first_name1" D.string
            |> DP.required "first_name2" D.string
        ]


firstNames : (String -> String -> String) -> Situation -> String
firstNames formatFirstNames situation =
    case situation of
        Single firstName ->
            firstName

        Couple firstName1 firstName2 ->
            formatFirstNames firstName1 firstName2
