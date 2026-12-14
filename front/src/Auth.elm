module Auth exposing
    ( Auth
    , Error(..)
    , encode
    , errorDescription
    , make
    )

import Email exposing (Email)
import Json.Encode as E exposing (Value)
import Password exposing (Password)
import Tokens exposing (AuthErrorTokens)
import Validate exposing (withError)


type alias Auth =
    { email : Email
    , password : Password
    }


encode : Auth -> Value
encode { email, password } =
    E.object
        [ ( "email", Email.toValue email )
        , ( "password", Password.encode password )
        ]


type Error
    = EmailError Email.Error
    | PasswordError Password.Error


errorDescription : AuthErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        EmailError e ->
            Email.errorDescription tokens.emailErrorTokens e

        PasswordError e ->
            Password.errorDescription tokens.passwordErrorTokens e


make : String -> String -> Result (List Error) Auth
make email password =
    Ok Auth
        |> withError EmailError (Email.make email)
        |> withError PasswordError (Password.make email password)
