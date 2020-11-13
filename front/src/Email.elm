module Email exposing (Email, decoder, make, parser, raw, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Parser
    exposing
        ( (|.)
        , (|=)
        , Parser
        , Step(..)
        , chompIf
        , chompWhile
        , getChompedString
        , loop
        , map
        , oneOf
        , run
        , succeed
        , symbol
        )


type Email
    = Email String


raw : Email -> String
raw (Email email) =
    email


make : String -> Result String Email
make string =
    run parser string
        |> Result.mapError (\_ -> "Email is invalid")


toValue : Email -> Value
toValue =
    raw >> E.string


decoder : Decoder Email
decoder =
    D.string
        |> D.andThen
            (\string ->
                case make string of
                    Ok email ->
                        D.succeed email

                    Err error ->
                        D.fail <| "Could not decode email: " ++ error
            )



-- parser


parser : Parser Email
parser =
    succeed ()
        |. dotString
        |. symbol "@"
        |. word
        |. chompIf isDot
        |. dotString
        |> getChompedString
        |> map Email


dotString : Parser String
dotString =
    succeed identity
        |. word
        |. loop "" loopHelper
        |> getChompedString


loopHelper : String -> Parser (Step String String)
loopHelper string =
    oneOf
        [ succeed (\s -> Loop (string ++ s))
            |= (succeed identity
                    |. chompIf isDot
                    |. word
                    |> getChompedString
               )
        , succeed () |> map (\_ -> Done string)
        ]


isDot : Char -> Bool
isDot c =
    c == '.'


word : Parser String
word =
    succeed identity
        |. chompIf isAText
        |. chompWhile isAText
        |> getChompedString


isAText : Char -> Bool
isAText c =
    Char.isAlphaNum c || List.member c [ '!', '#', '$', '%', '&', '\'', '*', '+', '-', '/', '=', '?', '^', '_', '`', '{', '|', '}', '~' ]
