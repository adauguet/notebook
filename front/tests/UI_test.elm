module UI_test exposing (suite)

import Element exposing (rgba255)
import Expect
import Test exposing (Test, describe, test)
import UI exposing (shadowsToString)


suite : Test
suite =
    describe "UI"
        [ describe "shadows"
            [ test "should produce multiple box shadows" <|
                \_ ->
                    Expect.equal
                        (shadowsToString
                            [ { offset = ( 1, 2 )
                              , blur = 3
                              , spread = 4
                              , color = rgba255 10 20 30 0.456
                              }
                            , { offset = ( 5, 6 )
                              , blur = 7
                              , spread = 8
                              , color = rgba255 50 60 70 0.89
                              }
                            ]
                        )
                        "1px 2px 3px 4px rgba(10, 20, 30, 0.456), 5px 6px 7px 8px rgba(50, 60, 70, 0.89)"
            ]
        ]
