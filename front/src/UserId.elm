module UserId exposing (UserId, decoder, new, toString, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)


type UserId
    = UserId Int


new : Int -> UserId
new =
    UserId


toValue : UserId -> Value
toValue (UserId id) =
    E.int id


toString : UserId -> String
toString (UserId id) =
    String.fromInt id


decoder : Decoder UserId
decoder =
    D.map UserId D.int
