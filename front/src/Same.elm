module Same exposing (Same, andThenResult, new, raw)


type Same a
    = Same a


new : a -> a -> Maybe (Same a)
new a b =
    if a == b then
        Just <| Same a

    else
        Nothing


raw : Same a -> a
raw (Same a) =
    a


andThenResult : (a -> Result x b) -> Result x (Same a) -> Result x (Same b)
andThenResult f r =
    case r of
        Ok (Same v) ->
            f v |> Result.map Same

        Err e ->
            Err e
