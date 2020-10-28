module VerificationCode exposing (VerificationCode, encode, new, parser)

import Json.Encode as E exposing (Value)
import Url.Parser.Query as Query exposing (Parser)


type VerificationCode
    = VerificationCode String


new : String -> VerificationCode
new =
    VerificationCode


encode : VerificationCode -> Value
encode (VerificationCode token) =
    E.string token


parser : String -> Parser (Maybe VerificationCode)
parser =
    Query.string >> Query.map (Maybe.map VerificationCode)
