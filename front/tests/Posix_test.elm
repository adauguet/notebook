module Posix_test exposing (suite)

import Expect
import Fuzz exposing (intRange)
import Json.Decode as D
import Json.Encode as E
import Posix
import Test exposing (Test, describe, fuzz, test)
import Time


suite : Test
suite =
    let
        intFuzz =
            fuzz (intRange -1604401623 1604401623)
    in
    describe "The Posix module"
        [ let
            decode string =
                D.decodeString Posix.decoder string

            res int =
                Ok <| Time.millisToPosix int
          in
          describe "Posix.decoder"
            [ test "decoding 1 second" <| \_ -> Expect.equal (decode "1") (res 1000)
            , test "decoding 0 second" <| \_ -> Expect.equal (decode "0") (res 0)
            , test "decoding -1 second" <| \_ -> Expect.equal (decode "-1") (res -1000)
            , intFuzz "decoding a random number of seconds" <| \int -> Expect.equal (decode <| String.fromInt int) (res <| int * 1000)
            ]
        , let
            encode int =
                int
                    |> Time.millisToPosix
                    |> Posix.toValue
                    |> E.encode 0
          in
          describe "Posix.toValue"
            [ test "encoding 1 second" <| \_ -> Expect.equal (encode 1000) "1"
            , test "encoding 0 second" <| \_ -> Expect.equal (encode 0) "0"
            , test "encoding -1 second" <| \_ -> Expect.equal (encode -1000) "-1"
            , test "encoding 999 milliseconds" <| \_ -> Expect.equal (encode 999) "0"
            , intFuzz "encoding a random number of seconds" <| \int -> Expect.equal (encode (int * 1000)) (String.fromInt int)
            ]
        ]
