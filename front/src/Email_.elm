module Email_ exposing (Email, decoder, encode, make, parser, raw)

import Email
import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Url.Parser.Query as Query


type Email
    = Email String


raw : Email -> String
raw (Email email) =
    email


make : String -> Result String Email
make string =
    if Email.isValid string then
        Ok <| Email string

    else
        Err "Email is invalid."


encode : Email -> Value
encode =
    raw >> E.string


parser : String -> Query.Parser (Maybe Email)
parser =
    Query.string >> Query.map (Maybe.andThen <| make >> Result.toMaybe)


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
