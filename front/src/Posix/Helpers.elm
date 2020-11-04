module Posix.Helpers exposing (apply3, compose)


compose : (a -> b -> c) -> (c -> d) -> a -> b -> d
compose f g x y =
    g (f x y)


apply3 : a -> b -> c -> List (a -> b -> c -> d) -> List d
apply3 a b c =
    List.map (\f -> f a b c)
