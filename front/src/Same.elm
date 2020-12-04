module Same exposing (Same, andThenResult, map, mapResult, new, raw)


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


map : (a -> b) -> Same a -> Same b
map f (Same a) =
    Same (f a)


mapResult : (a -> Result x b) -> Same a -> Result x (Same b)
mapResult f (Same a) =
    f a |> Result.map Same


andThenResult : (a -> Result x b) -> Result x (Same a) -> Result x (Same b)
andThenResult f r =
    case r of
        Ok (Same v) ->
            f v |> Result.map Same

        Err e ->
            Err e
