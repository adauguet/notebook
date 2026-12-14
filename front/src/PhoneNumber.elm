module PhoneNumber exposing
    ( Error(..)
    , PhoneNumber
    , decoder
    , format
    , isCharValid
    , parser
    , raw
    , toValue
    , validate
    )

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Parser
    exposing
        ( (|.)
        , (|=)
        , Parser
        , Step(..)
        , andThen
        , chompWhile
        , end
        , getChompedString
        , loop
        , map
        , oneOf
        , problem
        , run
        , succeed
        , symbol
        )
import String.Extra as String


type PhoneNumber
    = PhoneNumber String
    | PhoneNumberInvalid String


raw : PhoneNumber -> String
raw phoneNumber =
    case phoneNumber of
        PhoneNumber string ->
            string

        PhoneNumberInvalid string ->
            string


type Error
    = Invalid


make : String -> Result Error PhoneNumber
make string =
    run parser string
        |> Result.mapError (\_ -> Invalid)


validate : String -> Result Error PhoneNumber
validate string =
    run parser string
        |> Result.mapError (\_ -> Invalid)
        |> Result.map (\_ -> PhoneNumber string)


decoder : Decoder PhoneNumber
decoder =
    D.string
        |> D.andThen
            (\string ->
                case make string of
                    Ok phoneNumber ->
                        D.succeed phoneNumber

                    Err Invalid ->
                        D.succeed <| PhoneNumberInvalid string
            )


toValue : PhoneNumber -> Value
toValue phoneNumber =
    case phoneNumber of
        PhoneNumber valid ->
            E.string valid

        PhoneNumberInvalid invalid ->
            E.string invalid


isCharValid : Char -> Bool
isCharValid char =
    Char.isDigit char || List.member char [ ' ', '+', '(', ')' ]


format : PhoneNumber -> String
format phoneNumber =
    case phoneNumber of
        PhoneNumber valid ->
            "0" ++ valid |> String.break 2 |> String.join " "

        PhoneNumberInvalid invalid ->
            invalid



-- parser


whitespace : Parser ()
whitespace =
    chompWhile (\c -> c == ' ')


countryCode : Parser ()
countryCode =
    oneOf
        [ succeed ()
            |. symbol "+"
            |. whitespace
            |. symbol "33"
            |. whitespace
        , succeed ()
            |. symbol "00"
            |. whitespace
            |. symbol "33"
            |. whitespace
        , succeed ()
            |. symbol "0"
        ]


localNumber : Parser String
localNumber =
    let
        checkLength s =
            if String.length s == 9 then
                succeed s

            else
                problem "A french phone number should have 9 local digits"
    in
    localNumberStr
        |. end
        |> andThen checkLength


localNumberStr : Parser String
localNumberStr =
    loop [] localHelp
        |> Parser.map String.concat


localHelp : List String -> Parser (Step (List String) (List String))
localHelp nums =
    let
        checkNum numsSoFar num =
            if String.length num > 0 then
                Loop (num :: numsSoFar)

            else
                Done (List.reverse numsSoFar)
    in
    succeed (checkNum nums)
        |= (getChompedString <| chompWhile Char.isDigit)
        |. whitespace


parser : Parser PhoneNumber
parser =
    succeed identity
        |. countryCode
        |= localNumber
        |> map PhoneNumber
