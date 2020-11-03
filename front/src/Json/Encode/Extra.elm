module Json.Encode.Extra exposing (maybe)

import Json.Encode as E exposing (Value)


maybe : (a -> Value) -> Maybe a -> Value
maybe toValue m =
    case m of
        Just a ->
            toValue a

        Nothing ->
            E.null
