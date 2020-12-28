module En_test exposing (suite)

import Expect
import Language exposing (Language(..))
import Language.En exposing (formatTimeInterval)
import Test exposing (Test, describe, test)
import Time exposing (millisToPosix)


suite : Test
suite =
    let
        format to =
            formatTimeInterval (millisToPosix 0) (millisToPosix to)
    in
    describe "module Language.EN"
        [ describe "formatTimeInterval"
            [ test "test 1 second" <|
                \_ ->
                    Expect.equal (format 1000) "just now"
            , test "test 29 seconds" <|
                \_ ->
                    Expect.equal (format <| 29 * 1000) "just now"
            , test "test 30 seconds" <|
                \_ ->
                    Expect.equal (format <| 30 * 1000) "30 seconds ago"
            , test "test 59 seconds" <|
                \_ ->
                    Expect.equal (format <| 59 * 1000) "59 seconds ago"
            , test "test 1 minute" <|
                \_ ->
                    Expect.equal (format <| 1 * 60 * 1000) "a minute ago"
            , test "test 2 minutes" <|
                \_ ->
                    Expect.equal (format <| 2 * 60 * 1000) "2 minutes ago"
            , test "test 3 minutes" <|
                \_ ->
                    Expect.equal (format <| 3 * 60 * 1000) "3 minutes ago"
            , test "test 59 minutes" <|
                \_ ->
                    Expect.equal (format <| 59 * 60 * 1000) "59 minutes ago"
            , test "test 1 hour" <|
                \_ ->
                    Expect.equal (format <| 1 * 60 * 60 * 1000) "an hour ago"
            , test "test 2 hour" <|
                \_ ->
                    Expect.equal (format <| 2 * 60 * 60 * 1000) "2 hours ago"
            , test "test 1 day" <|
                \_ ->
                    Expect.equal (format <| 24 * 60 * 60 * 1000) "yesterday"
            , test "test 2 days" <|
                \_ ->
                    Expect.equal (format <| 2 * 24 * 60 * 60 * 1000) "2 days ago"
            , test "test 29 days" <|
                \_ ->
                    Expect.equal (format <| 29 * 24 * 60 * 60 * 1000) "29 days ago"
            , test "test 1 month" <|
                \_ ->
                    Expect.equal (format <| 30 * 24 * 60 * 60 * 1000) "last month"
            , test "test 2 months" <|
                \_ ->
                    Expect.equal (format <| 2 * 30 * 24 * 60 * 60 * 1000) "2 months ago"
            , test "test 1 year" <|
                \_ ->
                    Expect.equal (format <| 365 * 24 * 60 * 60 * 1000) "last year"
            , test "test 2 years" <|
                \_ ->
                    Expect.equal (format <| 2 * 365 * 24 * 60 * 60 * 1000) "2 years ago"
            ]
        ]
