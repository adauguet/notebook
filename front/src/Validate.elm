module Validate exposing (with, withError)


with : Result x a -> Result (List x) (a -> b) -> Result (List x) b
with result pipe =
    case pipe of
        Ok f ->
            case result of
                Ok x ->
                    Ok (f x)

                Err error ->
                    Err [ error ]

        Err list ->
            case result of
                Ok _ ->
                    Err list

                Err error ->
                    Err (error :: list)


withError : (x -> y) -> Result x a -> Result (List y) (a -> b) -> Result (List y) b
withError toError result pipe =
    case pipe of
        Ok f ->
            case result of
                Ok x ->
                    Ok (f x)

                Err error ->
                    Err [ toError error ]

        Err list ->
            case result of
                Ok _ ->
                    Err list

                Err error ->
                    Err (toError error :: list)
