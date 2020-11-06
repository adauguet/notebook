module Route exposing (Route(..), parse, push, pushHome)

import Browser.Navigation exposing (Key, pushUrl)
import Email_ as Email exposing (Email)
import Home.Route as Home
import ResetToken exposing (ResetToken)
import Url exposing (Url)
import Url.Parser exposing ((</>), (<?>), Parser, map, oneOf, s)
import VerificationCode exposing (VerificationCode)


type Route
    = Home Home.Route
    | CreateAccount
    | Login
    | ForgotPassword
    | VerifyEmail (Maybe VerificationCode) (Maybe Email)
    | ResetPassword (Maybe ResetToken) (Maybe Email)


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Home Home.parser
        , map CreateAccount (s "create")
        , map ForgotPassword (s "login" </> s "forgot-password")
        , map Login (s "login")
        , map VerifyEmail (s "account" </> s "verify" <?> VerificationCode.parser "code" <?> Email.parser "email")
        , map ResetPassword (s "login" </> s "reset" <?> ResetToken.parser "token" <?> Email.parser "email")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        Home subRoute ->
            Home.toPieces subRoute

        CreateAccount ->
            [ "create" ]

        Login ->
            [ "login" ]

        ForgotPassword ->
            [ "login", "forgot-password" ]

        VerifyEmail _ _ ->
            [ "account", "verify" ]

        ResetPassword _ _ ->
            [ "login", "reset" ]


toString : Route -> String
toString route =
    "/" ++ String.join "/" (toPieces route)


parse : Url -> Maybe Route
parse url =
    Url.Parser.parse parser url


push : Key -> Route -> Cmd msg
push key route =
    pushUrl key <| toString route


pushHome : Key -> Cmd msg
pushHome key =
    pushUrl key <| toString <| Home Home.Contacts
