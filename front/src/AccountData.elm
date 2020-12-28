module AccountData exposing (AccountData, Error(..), encode, errorDescription, make)

import Email exposing (Email)
import FirstName exposing (FirstName)
import Json.Encode as E exposing (Value)
import LastName exposing (LastName)
import Password exposing (Password)
import Same exposing (Same)
import Tokens exposing (AccountDataErrorTokens)
import Validate exposing (with)


type alias AccountData =
    { firstName : FirstName
    , lastName : LastName
    , email : Email
    , password : Same Password
    }


type Error
    = FirstName FirstName.Error
    | LastName LastName.Error
    | Email Email.Error
    | Password Password.Error
    | PasswordsDoNotMatch


errorDescription : AccountDataErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        FirstName e ->
            FirstName.errorDescription tokens.firstNameIsEmpty e

        LastName e ->
            LastName.errorDescription tokens.lastNameIsEmpty e

        Email e ->
            Email.errorDescription tokens.emailErrorTokens e

        Password e ->
            Password.errorDescription tokens.passwordErrorTokens e

        PasswordsDoNotMatch ->
            tokens.passwordsDoNotMatch


make : String -> String -> String -> String -> String -> Result (List Error) AccountData
make firstName lastName email password confirmPassword =
    Ok AccountData
        |> with (String.trim firstName |> FirstName.make |> Result.mapError FirstName)
        |> with (String.trim lastName |> LastName.make |> Result.mapError LastName)
        |> with (String.trim email |> Email.make |> Result.mapError Email)
        |> with (parsePassword email password confirmPassword)


encode : AccountData -> Value
encode data =
    E.object
        [ ( "first_name", FirstName.encode data.firstName )
        , ( "last_name", LastName.encode data.lastName )
        , ( "email", Email.toValue data.email )
        , ( "password", Password.encode <| Same.raw data.password )
        ]


parsePassword : String -> String -> String -> Result Error (Same Password)
parsePassword email password confirmPassword =
    Same.new password confirmPassword
        |> Result.fromMaybe PasswordsDoNotMatch
        |> Same.andThenResult (Password.make email >> Result.mapError Password)
