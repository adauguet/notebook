module AccountData exposing (AccountData, Error(..), encode, errorDescription, make)

import Email exposing (Email)
import FamilyName exposing (FamilyName)
import GivenName exposing (GivenName)
import Json.Encode as E exposing (Value)
import Password exposing (Password)
import Same exposing (Same)
import Tokens exposing (AccountDataErrorTokens)
import Validate exposing (with)


type alias AccountData =
    { givenName : GivenName
    , familyName : FamilyName
    , email : Email
    , password : Same Password
    }


type Error
    = GivenName GivenName.Error
    | FamilyName FamilyName.Error
    | Email Email.Error
    | Password Password.Error
    | PasswordsDoNotMatch


errorDescription : AccountDataErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        GivenName e ->
            GivenName.errorDescription tokens.givenNameIsEmpty e

        FamilyName e ->
            FamilyName.errorDescription tokens.familyNameIsEmpty e

        Email e ->
            Email.errorDescription tokens.emailErrorTokens e

        Password e ->
            Password.errorDescription tokens.passwordErrorTokens e

        PasswordsDoNotMatch ->
            tokens.passwordsDoNotMatch


make : String -> String -> String -> String -> String -> Result (List Error) AccountData
make givenName familyName email password confirmPassword =
    Ok AccountData
        |> with (String.trim givenName |> GivenName.make |> Result.mapError GivenName)
        |> with (String.trim familyName |> FamilyName.make |> Result.mapError FamilyName)
        |> with (String.trim email |> Email.make |> Result.mapError Email)
        |> with (parsePassword email password confirmPassword)


encode : AccountData -> Value
encode { givenName, familyName, email, password } =
    E.object
        [ ( "given_name", GivenName.encode givenName )
        , ( "family_name", FamilyName.encode familyName )
        , ( "email", Email.toValue email )
        , ( "password", Password.encode <| Same.raw password )
        ]


parsePassword : String -> String -> String -> Result Error (Same Password)
parsePassword email password confirmPassword =
    Same.new password confirmPassword
        |> Result.fromMaybe PasswordsDoNotMatch
        |> Same.andThenResult (Password.make email >> Result.mapError Password)
