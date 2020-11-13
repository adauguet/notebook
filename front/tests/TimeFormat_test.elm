module TimeFormat_test exposing (suite)

import Expect
import Language exposing (Language(..))
import Posix.Format
    exposing
        ( char
        , day
        , formatWithLanguage
        , group
        , hour
        , minute
        , month
        , second
        , weekday
        , year
        )
import Test exposing (Test, describe, test)
import Time exposing (utc)


suite : Test
suite =
    let
        posix =
            Time.millisToPosix 1604484793123
    in
    describe "The Posix.Format module"
        [ test "formatting a date in english" <|
            \_ ->
                Expect.equal
                    (formatWithLanguage EN
                        [ group " "
                            [ weekday
                            , day
                            , month
                            , year
                            ]
                        , char ' '
                        , group ":"
                            [ hour
                            , minute
                            , second
                            ]
                        ]
                        utc
                        posix
                    )
                    "Wednesday 4 November 2020 10:13:13"
        , test "formatting a date in french" <|
            \_ ->
                Expect.equal
                    (formatWithLanguage FR
                        [ group " "
                            [ weekday
                            , day
                            , month
                            , year
                            ]
                        , char ' '
                        , group ":"
                            [ hour
                            , minute
                            , second
                            ]
                        ]
                        utc
                        posix
                    )
                    "Mercredi 4 Novembre 2020 10:13:13"
        ]
