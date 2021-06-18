module FormAnswerData exposing (FormAnswerData, toValue)

import Address exposing (Address)
import Json.Encode as E exposing (Value)
import Situation exposing (Situation(..))


type alias FormAnswerData =
    { situation : Situation
    , lastName : String
    , address : Address
    }


toValue : FormAnswerData -> Value
toValue { situation, lastName, address } =
    case situation of
        Single firstName ->
            E.object
                [ ( "first_name", E.string firstName )
                , ( "last_name", E.string lastName )
                , ( "address", Address.toValue address )
                ]

        Couple firstName1 firstName2 ->
            E.object
                [ ( "first_name1", E.string firstName1 )
                , ( "first_name2", E.string firstName2 )
                , ( "last_name", E.string lastName )
                , ( "address", Address.toValue address )
                ]
