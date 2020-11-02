module Route exposing (Route(..), parse, push)

import Browser.Navigation exposing (Key, pushUrl)
import Email_ as Email exposing (Email)
import ResetToken exposing (ResetToken)
import Url exposing (Url)
import Url.Parser exposing ((</>), (<?>), Parser, map, oneOf, s, top)
import VerificationCode exposing (VerificationCode)


type Route
    = Home
    | CreateAccount
    | Login
    | ForgotPassword
    | VerifyEmail (Maybe VerificationCode) (Maybe Email)
    | ResetPassword (Maybe ResetToken) (Maybe Email)


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Home top
        , map CreateAccount (s "create")
        , map ForgotPassword (s "login" </> s "forgot-password")
        , map Login (s "login")
        , map VerifyEmail (s "account" </> s "verify" <?> VerificationCode.parser "code" <?> Email.parser "email")
        , map ResetPassword (s "login" </> s "reset" <?> ResetToken.parser "token" <?> Email.parser "email")
        ]


toString : Route -> String
toString route =
    "/" ++ String.join "/" (toPieces route)


toPieces : Route -> List String
toPieces route =
    case route of
        Home ->
            []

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


parse : Url -> Maybe Route
parse url =
    Url.Parser.parse parser url


push : Key -> Route -> Cmd msg
push key route =
    pushUrl key <| toString route
