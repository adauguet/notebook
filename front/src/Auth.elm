module Auth exposing
    ( Auth
    , Email
    , Password
    , makeAuth
    , makeEmail
    , makePassword
    , rawEmail
    , rawPassword
    )

import Email


type alias Auth =
    { email : Email
    , password : Password
    }


makeAuth : String -> String -> Result (List String) Auth
makeAuth emailString passwordString =
    case ( makeEmail emailString, makePassword passwordString ) of
        ( Ok email, Ok password ) ->
            Ok <| Auth email password

        ( Ok _, Err error ) ->
            Err [ error ]

        ( Err error, Ok _ ) ->
            Err [ error ]

        ( Err error1, Err error2 ) ->
            Err [ error1, error2 ]


type Email
    = Email String


rawEmail : Email -> String
rawEmail (Email raw) =
    raw


makeEmail : String -> Result String Email
makeEmail string =
    if Email.isValid string then
        Ok <| Email string

    else
        Err "Email is invalid"


type Password
    = Password String


makePassword : String -> Result String Password
makePassword string =
    if String.length string >= 20 then
        Ok <| Password string

    else
        Err "Password must be at least 20 characters long."


rawPassword : Password -> String
rawPassword (Password raw) =
    raw
