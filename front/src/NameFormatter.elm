module NameFormatter exposing (NameFormatter, bar, foo)

import FirstName exposing (FirstName, toString)
import LastName exposing (LastName)


type alias NameFormatter =
    FirstName -> LastName -> String


foo : NameFormatter
foo firstName lastName =
    String.toUpper (LastName.toString lastName) ++ ", " ++ FirstName.toString firstName


bar : NameFormatter
bar firstName lastName =
    FirstName.toString firstName ++ " " ++ String.toUpper (LastName.toString lastName)
