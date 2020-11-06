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
    describe "The Posix module"
        [ describe "Posix.decoder"
            [ test "decoding 1 second" <|
                \_ ->
                    let
                        result =
                            D.decodeString Posix.decoder "1"
                    in
                    Expect.equal result (Ok <| Time.millisToPosix 1000)
            , test "decoding 0 second" <|
                \_ ->
                    let
                        result =
                            D.decodeString Posix.decoder "0"
                    in
                    Expect.equal result (Ok <| Time.millisToPosix 0)
            , test "decoding -1 second" <|
                \_ ->
                    let
                        result =
                            D.decodeString Posix.decoder "-1"
                    in
                    Expect.equal result (Ok <| Time.millisToPosix -1000)
            , fuzz (intRange -1604401623 1604401623) "decoding a random number of seconds" <|
                \int ->
                    let
                        result =
                            D.decodeString Posix.decoder (String.fromInt int)
                    in
                    Expect.equal result (Ok <| Time.millisToPosix <| int * 1000)
            ]
        , describe "Posix.toValue"
            [ test "encoding 1 second" <|
                \_ ->
                    let
                        result =
                            E.encode 0 <| (Posix.toValue <| Time.millisToPosix 1000)
                    in
                    Expect.equal result "1"
            , test "encoding 0 second" <|
                \_ ->
                    let
                        result =
                            E.encode 0 <| (Posix.toValue <| Time.millisToPosix 0)
                    in
                    Expect.equal result "0"
            , test "encoding -1 second" <|
                \_ ->
                    let
                        result =
                            E.encode 0 <| (Posix.toValue <| Time.millisToPosix -1000)
                    in
                    Expect.equal result "-1"
            , test "encoding 999 milliseconds" <|
                \_ ->
                    let
                        result =
                            E.encode 0 <| Posix.toValue <| Time.millisToPosix 999
                    in
                    Expect.equal result "0"
            , fuzz (intRange -1604401623 1604401623) "encoding a random number of seconds" <|
                \int ->
                    let
                        result =
                            E.encode 0 <| Posix.toValue <| Time.millisToPosix <| int * 1000
                    in
                    Expect.equal result <| String.fromInt int
            ]
        ]
