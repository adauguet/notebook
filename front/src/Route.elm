module Route exposing (Route(..), link, parse, push, pushHome, replaceByHome)

import Browser.Navigation exposing (Key, pushUrl, replaceUrl)
import Element exposing (Attribute, Element)
import Email exposing (Email)
import Home.Route as Home
import ResetToken exposing (ResetToken)
import UUID exposing (UUID)
import Url exposing (Url)
import Url.Parser exposing ((</>), (<?>), Parser, map, oneOf, s)
import Url.Parser.Extra exposing (uuid)
import Url.Parser.Query as Query
import VerificationCode exposing (VerificationCode)


type Route
    = Home Home.Route
    | CreateAccount
    | Onboarding
    | Login
    | ForgotPassword
    | VerifyEmail (Maybe VerificationCode) (Maybe Email)
    | ResetPassword (Maybe ResetToken) (Maybe Email)
    | Legal
    | CGU
    | Form UUID


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map Home Home.parser
        , map CreateAccount (s "create")
        , map Onboarding (s "onboarding")
        , map ForgotPassword (s "login" </> s "forgot-password")
        , map Login (s "login")
        , map VerifyEmail (s "account" </> s "verify" <?> VerificationCode.parser "code" <?> email "email")
        , map ResetPassword (s "login" </> s "reset" <?> ResetToken.parser "token" <?> email "email")
        , map Legal (s "legal")
        , map CGU (s "cgu")
        , map Form (s "form" </> uuid)
        ]


email : String -> Query.Parser (Maybe Email)
email =
    Query.string >> Query.map (Maybe.andThen (Email.make >> Result.toMaybe))


toPieces : Route -> List String
toPieces route =
    case route of
        Home subRoute ->
            Home.toPieces subRoute

        CreateAccount ->
            [ "create" ]

        Onboarding ->
            [ "onboarding" ]

        Login ->
            [ "login" ]

        ForgotPassword ->
            [ "login", "forgot-password" ]

        VerifyEmail _ _ ->
            [ "account", "verify" ]

        ResetPassword _ _ ->
            [ "login", "reset" ]

        Legal ->
            [ "legal" ]

        CGU ->
            [ "cgu" ]

        Form uuid_ ->
            [ "form", UUID.toString uuid_ ]


toString : Route -> String
toString route =
    "/" ++ String.join "/" (toPieces route)


parse : Url -> Maybe Route
parse url =
    Url.Parser.parse parser url


push : Key -> Route -> Cmd msg
push key route =
    pushUrl key <| toString route


pushHome : Key -> Home.Route -> Cmd msg
pushHome key route =
    pushUrl key <| toString <| Home route


replaceByHome : Key -> Home.Route -> Cmd msg
replaceByHome key route =
    replaceUrl key <| toString <| Home route


link : List (Attribute msg) -> { route : Route, label : Element msg } -> Element msg
link attributes { route, label } =
    Element.link attributes { url = toString route, label = label }
