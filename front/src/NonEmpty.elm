module NonEmpty exposing
    ( NonEmpty
    , add
    , all
    , any
    , fromElement
    , fromList
    , isSingleton
    , length
    , removeAt
    , setAt
    , toList
    , withDefault
    )

import List.Extra as List


type NonEmpty a
    = NonEmpty a (List a)


fromElement : a -> NonEmpty a
fromElement element =
    NonEmpty element []


fromList : List a -> Maybe (NonEmpty a)
fromList list =
    case list of
        [] ->
            Nothing

        x :: xs ->
            Just <| NonEmpty x xs


toList : NonEmpty a -> List a
toList (NonEmpty x xs) =
    x :: xs


setAt : Int -> a -> NonEmpty a -> NonEmpty a
setAt index element (NonEmpty x xs) =
    case index of
        0 ->
            NonEmpty element xs

        _ ->
            NonEmpty x (List.setAt (index - 1) element xs)


removeAt : Int -> NonEmpty a -> Maybe (NonEmpty a)
removeAt index (NonEmpty x xs) =
    case index of
        0 ->
            case xs of
                [] ->
                    Nothing

                x1 :: x1s ->
                    Just <| NonEmpty x1 x1s

        _ ->
            Just <| NonEmpty x (List.removeAt (index - 1) xs)


add : a -> NonEmpty a -> NonEmpty a
add element (NonEmpty x xs) =
    NonEmpty x (xs ++ [ element ])


isSingleton : NonEmpty a -> Bool
isSingleton (NonEmpty _ xs) =
    List.isEmpty xs


all : (a -> Bool) -> NonEmpty a -> Bool
all f (NonEmpty x xs) =
    f x && List.all f xs


length : NonEmpty a -> Int
length (NonEmpty _ xs) =
    1 + List.length xs


any : (a -> Bool) -> NonEmpty a -> Bool
any f (NonEmpty x xs) =
    f x || List.any f xs


withDefault : a -> Maybe (NonEmpty a) -> NonEmpty a
withDefault =
    fromElement >> Maybe.withDefault
