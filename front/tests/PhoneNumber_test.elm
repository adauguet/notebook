module PhoneNumber_test exposing (suite)

import Expect
import Parser exposing (run)
import PhoneNumber exposing (parser)
import Test exposing (Test, describe, test)


suite : Test
suite =
    let
        runMap string =
            run parser string |> Result.map PhoneNumber.raw
    in
    describe "PhoneNumber parser"
        [ describe "shoud succeed" <|
            List.map
                (\( phoneNumber, result ) ->
                    test ("should succeed with " ++ phoneNumber) <|
                        \_ -> Expect.equal (runMap phoneNumber) (Ok result)
                )
                [ ( "06 00 00 00 03", "638377163" )
                , ( "+33 6 00 00 00 01", "638377163" )
                , ( "0033 6 38 37 71 63", "638377163" )
                , ( "+33600000008", "638377163" )
                , ( "+33 600 00 00 02", "607671433" )
                ]
        ]
