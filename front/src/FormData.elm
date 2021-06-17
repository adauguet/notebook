module FormData exposing (FormData, toValue)

import Json.Encode as E exposing (Value)


type alias FormData =
    { title : String
    , message : String
    }


toValue : FormData -> Value
toValue { title, message } =
    E.object
        [ ( "title", E.string title )
        , ( "message", E.string message )
        ]
