module TimeInterval.Format exposing
    ( formatTimeInterval
    , formatTimeIntervalRelative
    )

import Language exposing (Language(..))
import Language.En as En
import Language.Fr as Fr
import Time exposing (Posix)


type alias Formatter =
    Int -> Int -> Int -> Int -> Int -> Int -> String


formatTimeInterval : Language -> Int -> String
formatTimeInterval language millis =
    let
        seconds =
            millis // 1000

        minutes =
            seconds // 60

        hours =
            minutes // 60

        days =
            hours // 24

        months =
            days // 30

        years =
            days // 365
    in
    formatter language seconds minutes hours days months years


formatTimeIntervalRelative : Language -> Posix -> Posix -> String
formatTimeIntervalRelative language from to =
    formatTimeInterval language <| abs <| Time.posixToMillis from - Time.posixToMillis to


formatter : Language -> Formatter
formatter language =
    case language of
        EN ->
            En.formatTimeInterval

        FR ->
            Fr.formatTimeInterval
