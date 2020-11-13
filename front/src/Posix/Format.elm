module Posix.Format exposing
    ( char
    , day
    , format
    , formatWithLanguage
    , group
    , hour
    , minute
    , month
    , second
    , text
    , weekday
    , year
    )

import Language exposing (Language(..))
import Language.En as En
import Language.Fr as Fr
import Posix.Helpers exposing (apply3, compose)
import Time exposing (Month(..), Posix, Weekday(..), Zone)


type alias Formatter =
    Language -> Zone -> Posix -> String


group : String -> List Formatter -> Formatter
group separator formatters language zone posix =
    apply3 language zone posix formatters |> String.join separator


formatWithLanguage : Language -> List Formatter -> Zone -> Posix -> String
formatWithLanguage language formatters zone posix =
    apply3 language zone posix formatters |> String.join ""


format : List Formatter -> Zone -> Posix -> String
format formatters zone posix =
    apply3 Language.EN zone posix formatters |> String.join ""



-- localizedFormatter


type alias LocalizedFormatter =
    { weekdayToString : Weekday -> String
    , monthToString : Month -> String
    }


localizedFormatter : Language -> LocalizedFormatter
localizedFormatter language =
    case language of
        EN ->
            { weekdayToString = En.weekdayToString
            , monthToString = En.monthToString
            }

        FR ->
            { weekdayToString = Fr.weekdayToString
            , monthToString = Fr.monthToString
            }



-- tokens


weekday : Formatter
weekday language =
    compose Time.toWeekday (localizedFormatter language).weekdayToString


month : Formatter
month language =
    compose Time.toMonth (localizedFormatter language).monthToString


day : Formatter
day _ =
    compose Time.toDay String.fromInt


year : Formatter
year _ =
    compose Time.toYear String.fromInt


hour : Formatter
hour _ zone posix =
    Time.toHour zone posix
        |> String.fromInt
        |> String.padLeft 2 '0'


minute : Formatter
minute _ zone posix =
    Time.toMinute zone posix
        |> String.fromInt
        |> String.padLeft 2 '0'


second : Formatter
second _ zone posix =
    Time.toSecond zone posix
        |> String.fromInt
        |> String.padLeft 2 '0'


text : String -> Formatter
text string =
    \_ _ _ -> string


char : Char -> Formatter
char c =
    \_ _ _ -> String.fromChar c
