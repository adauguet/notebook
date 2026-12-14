module Json.Encode.Extra exposing (maybe, maybeString)

import Json.Encode as E exposing (Value)


maybe : (a -> Value) -> Maybe a -> Value
maybe encode mValue =
    case mValue of
        Just value ->
            encode value

        Nothing ->
            E.null


maybeString : Maybe String -> Value
maybeString =
    maybe E.string
