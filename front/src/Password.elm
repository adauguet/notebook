module Password exposing
    ( Error(..)
    , Password
    , encode
    , errorDescription
    , make
    )

import Bytes exposing (Bytes)
import Bytes.Encode as Encode
import Hex.Convert as Hex
import HmacSha1
import HmacSha1.Key as Key
import Json.Encode as E exposing (Value)
import PBKDF2 exposing (pbkdf2)
import Tokens exposing (PasswordErrorTokens)


hmacSha1 : Bytes -> Bytes -> Bytes
hmacSha1 key message =
    HmacSha1.fromBytes (Key.fromBytes key) message
        |> HmacSha1.toBytes


make : String -> String -> Result Error Password
make email password =
    let
        minimumLength =
            20
    in
    if String.length password >= minimumLength then
        let
            p =
                Encode.encode <| Encode.string password

            s =
                Encode.encode <| Encode.string <| (email ++ "UQZbWhg2FFJ7da9e")
        in
        pbkdf2 ( hmacSha1, 20 ) p s 4096 32
            |> Result.map (Hex.toString >> String.toLower >> Password)
            |> Result.mapError PasswordHashingError

    else
        Err <| PasswordIsLessThan minimumLength


type Error
    = PasswordIsLessThan Int
    | PasswordHashingError PBKDF2.Error


errorDescription : PasswordErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        PasswordIsLessThan int ->
            tokens.passwordMustBeAtLeast int

        PasswordHashingError _ ->
            tokens.hashingError


type Password
    = Password String


encode : Password -> Value
encode (Password password) =
    E.string password
