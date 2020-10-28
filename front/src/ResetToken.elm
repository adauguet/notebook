module ResetToken exposing (ResetToken, encode, parser)

import Json.Encode as E exposing (Value)
import Url.Parser.Query as Query exposing (Parser)


type ResetToken
    = ResetToken String


parser : String -> Parser (Maybe ResetToken)
parser =
    Query.string >> Query.map (Maybe.map ResetToken)


encode : ResetToken -> Value
encode (ResetToken token) =
    E.string token
