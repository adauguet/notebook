module Demo.Route exposing
    ( CreateAccountRoute(..)
    , ForgotPasswordRoute(..)
    , LoginRoute(..)
    , ResetPasswordRoute(..)
    , Route(..)
    , link
    , parse
    , push
    )

import Browser.Navigation exposing (Key, pushUrl)
import Element exposing (Attribute, Element)
import Url exposing (Url)
import Url.Parser exposing ((</>), Parser, map, oneOf, s)


type Route
    = CreateAccount CreateAccountRoute
    | Login LoginRoute
    | ForgotPassword ForgotPasswordRoute
    | ResetPassword ResetPasswordRoute


type CreateAccountRoute
    = CreateAccountInitial
    | CreateAccountLoading
    | CreateAccountError
    | CreateAccountSuccess


type LoginRoute
    = LoginInitial
    | LoginLoading
    | LoginError


type ForgotPasswordRoute
    = ForgotPasswordInitial
    | ForgotPasswordLoading
    | ForgotPasswordError
    | ForgotPasswordSuccess


type ResetPasswordRoute
    = ResetPasswordInitial
    | ResetPasswordError
    | ResetPasswordPasswordError
    | ResetPasswordSuccess


parser : Parser (Route -> a) a
parser =
    oneOf
        [ map (CreateAccount CreateAccountInitial) (s "create" </> s "initial")
        , map (CreateAccount CreateAccountLoading) (s "create" </> s "loading")
        , map (CreateAccount CreateAccountError) (s "create" </> s "error")
        , map (CreateAccount CreateAccountSuccess) (s "create" </> s "success")
        , map (Login LoginInitial) (s "login" </> s "initial")
        , map (Login LoginLoading) (s "login" </> s "loading")
        , map (Login LoginError) (s "login" </> s "error")
        , map (ForgotPassword ForgotPasswordInitial) (s "forgot-password" </> s "initial")
        , map (ForgotPassword ForgotPasswordLoading) (s "forgot-password" </> s "loading")
        , map (ForgotPassword ForgotPasswordError) (s "forgot-password" </> s "error")
        , map (ForgotPassword ForgotPasswordSuccess) (s "forgot-password" </> s "success")
        , map (ResetPassword ResetPasswordInitial) (s "reset-password" </> s "initial")
        , map (ResetPassword ResetPasswordError) (s "reset-password" </> s "error")
        , map (ResetPassword ResetPasswordPasswordError) (s "reset-password" </> s "password-error")
        , map (ResetPassword ResetPasswordSuccess) (s "reset-password" </> s "success")
        ]


toPieces : Route -> List String
toPieces route =
    case route of
        CreateAccount CreateAccountInitial ->
            [ "create", "initial" ]

        CreateAccount CreateAccountLoading ->
            [ "create", "loading" ]

        CreateAccount CreateAccountError ->
            [ "create", "error" ]

        CreateAccount CreateAccountSuccess ->
            [ "create", "success" ]

        Login LoginInitial ->
            [ "login", "initial" ]

        Login LoginError ->
            [ "login", "error" ]

        Login LoginLoading ->
            [ "login", "loading" ]

        ForgotPassword ForgotPasswordInitial ->
            [ "forgot-password", "initial" ]

        ForgotPassword ForgotPasswordLoading ->
            [ "forgot-password", "loading" ]

        ForgotPassword ForgotPasswordError ->
            [ "forgot-password", "error" ]

        ForgotPassword ForgotPasswordSuccess ->
            [ "forgot-password", "success" ]

        ResetPassword ResetPasswordInitial ->
            [ "reset-password", "initial" ]

        ResetPassword ResetPasswordError ->
            [ "reset-password", "error" ]

        ResetPassword ResetPasswordPasswordError ->
            [ "reset-password", "password-error" ]

        ResetPassword ResetPasswordSuccess ->
            [ "reset-password", "success" ]


toString : Route -> String
toString route =
    "/" ++ String.join "/" (toPieces route)


parse : Url -> Maybe Route
parse url =
    Url.Parser.parse parser url


push : Key -> Route -> Cmd msg
push key route =
    pushUrl key <| toString route


link : List (Attribute msg) -> { route : Route, label : Element msg } -> Element msg
link attributes { route, label } =
    Element.link attributes { url = toString route, label = label }
