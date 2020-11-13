module Email_test exposing (suite)

import Email exposing (parser)
import Expect
import Parser exposing (Problem(..), run)
import Test exposing (Test, describe, test)


suite : Test
suite =
    let
        runMap string =
            run parser string |> Result.map Email.raw
    in
    describe "EmailParser"
        [ describe "should succeed" <|
            List.map
                (\email ->
                    test ("should succeed with " ++ email) <|
                        \_ ->
                            Expect.equal (runMap email) (Ok email)
                )
                [ "person19@example.com"
                , "person26@example.com"
                , "a.a@a.a"
                , "person7@example.com"
                , "person14@example.com"
                ]
        , test "should fail if 2 consecutive dots" <|
            \_ ->
                Expect.equal
                    (runMap "person15@example.com")
                    (Err [ { col = 9, problem = UnexpectedChar, row = 1 } ])
        , test "should fail if leading dot" <|
            \_ ->
                Expect.equal
                    (runMap "person16@example.com")
                    (Err [ { col = 1, problem = UnexpectedChar, row = 1 } ])
        , test "should fail if trailing dot" <|
            \_ ->
                Expect.equal
                    (runMap "person17@example.com")
                    (Err [ { col = 17, problem = UnexpectedChar, row = 1 } ])
        , test "should fail if domain does not contain a dot" <|
            \_ ->
                Expect.equal
                    (runMap "dauguet.antoine@gmail")
                    (Err [ { col = 22, problem = UnexpectedChar, row = 1 } ])
        , test "should fail if empty" <|
            \_ ->
                Expect.equal
                    (runMap "")
                    (Err [ { col = 1, problem = UnexpectedChar, row = 1 } ])
        ]
