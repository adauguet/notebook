module Posix exposing (decoder, toValue)

import Basics.Extra exposing (flip)
import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Time exposing (Posix)


decoder : Decoder Posix
decoder =
    D.map ((*) 1000 >> floor >> Time.millisToPosix) D.float


toValue : Posix -> Value
toValue =
    Time.posixToMillis >> flip (//) 1000 >> E.int
