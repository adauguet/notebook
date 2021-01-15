module Demo exposing (main)

import Auth
import Browser exposing (Document, UrlRequest)
import Browser.Events exposing (onResize)
import Browser.Navigation exposing (Key)
import Demo.Route as Route exposing (ForgotPasswordRoute(..), Route(..))
import Element
    exposing
        ( Device
        , Element
        , centerX
        , centerY
        , classifyDevice
        , column
        , el
        , fill
        , height
        , layout
        , mouseOver
        , moveRight
        , none
        , padding
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Email
import Host
import Language
import Page.CreateAccount as CreateAccount
import Page.ForgotPassword as ForgotPassword
import Page.Login as Login
import Page.ResetPassword as ResetPassword
import ResetToken
import Tokens exposing (Tokens)
import UI.Color as Color
import UI.Color.Tailwind as Color
import Url exposing (Url)


type alias Model =
    { key : Key
    , page : Page
    , device : Device
    }


type Page
    = NotFound
    | CreateAccount CreateAccount.Model
    | Login Login.Model
    | ForgotPassword ForgotPassword.Model
    | ResetPassword ResetPassword.Model
    | Redirect
    | Error String


init : Flags -> Url -> Key -> ( Model, Cmd Msg )
init window url key =
    changeRoute (Route.parse url)
        { key = key
        , page = Redirect
        , device = classifyDevice window
        }


type Msg
    = UrlChanged Url
    | ClickedLink UrlRequest
    | GotDevice Device
    | GotCreateAccountMsg CreateAccount.Msg
    | GotLoginMsg Login.Msg
    | GotForgotPasswordMsg ForgotPassword.Msg
    | GotResetPasswordMsg ResetPassword.Msg


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        UrlChanged url ->
            changeRoute (Route.parse url) model

        ClickedLink urlRequest ->
            case urlRequest of
                Browser.Internal url ->
                    case Route.parse url of
                        Just route ->
                            ( model, Route.push model.key route )

                        Nothing ->
                            ( model, Cmd.none )

                Browser.External href ->
                    ( model, Browser.Navigation.load href )

        GotDevice device ->
            ( { model | device = device }, Cmd.none )

        GotCreateAccountMsg _ ->
            ( model, Cmd.none )

        GotLoginMsg _ ->
            ( model, Cmd.none )

        GotForgotPasswordMsg _ ->
            ( model, Cmd.none )

        GotResetPasswordMsg _ ->
            ( model, Cmd.none )


changeRoute : Maybe Route -> Model -> ( Model, Cmd Msg )
changeRoute mRoute model =
    let
        key =
            model.key

        host =
            Host.make ""
    in
    case mRoute of
        Just route ->
            case route of
                Route.CreateAccount createAccountRoute ->
                    let
                        subModel =
                            CreateAccount.init key host
                    in
                    case createAccountRoute of
                        Route.CreateAccountInitial ->
                            ( { model | page = CreateAccount subModel }, Cmd.none )

                        Route.CreateAccountLoading ->
                            ( { model | page = CreateAccount { subModel | state = CreateAccount.Loading 0 } }, Cmd.none )

                        Route.CreateAccountError ->
                            ( { model | page = CreateAccount { subModel | state = CreateAccount.Form <| CreateAccount.Error CreateAccount.UserAlreadyExists } }, Cmd.none )

                        Route.CreateAccountSuccess ->
                            ( { model | page = CreateAccount { subModel | state = CreateAccount.Success Email.demo } }, Cmd.none )

                Route.Login loginRoute ->
                    let
                        loginModel =
                            Login.init key host { email = "person10@example.com", password = "coucou" }
                    in
                    case loginRoute of
                        Route.LoginInitial ->
                            ( { model | page = Login loginModel }, Cmd.none )

                        Route.LoginLoading ->
                            ( { model | page = Login { loginModel | state = Login.Loading 0 } }, Cmd.none )

                        Route.LoginError ->
                            ( { model | page = Login { loginModel | state = Login.Error Login.InvalidAuth } }, Cmd.none )

                Route.ForgotPassword forgotPasswordRoute ->
                    let
                        forgotPasswordModel =
                            ForgotPassword.init host

                        withEmail =
                            { forgotPasswordModel | email = "person19@example.com" }
                    in
                    case forgotPasswordRoute of
                        Route.ForgotPasswordInitial ->
                            ( { model | page = ForgotPassword withEmail }, Cmd.none )

                        Route.ForgotPasswordLoading ->
                            ( { model | page = ForgotPassword { forgotPasswordModel | state = ForgotPassword.Loading 0 } }, Cmd.none )

                        Route.ForgotPasswordError ->
                            ( { model | page = ForgotPassword { withEmail | state = ForgotPassword.Error <| ForgotPassword.Email Email.Invalid } }, Cmd.none )

                        Route.ForgotPasswordSuccess ->
                            ( { model | page = ForgotPassword { forgotPasswordModel | state = ForgotPassword.Success Email.demo } }, Cmd.none )

                Route.ResetPassword resetPasswordRoute ->
                    let
                        resetPasswordModel =
                            ResetPassword.init key host Email.demo ResetToken.demo
                    in
                    case resetPasswordRoute of
                        Route.ResetPasswordInitial ->
                            ( { model | page = ResetPassword resetPasswordModel }, Cmd.none )

                        Route.ResetPasswordError ->
                            ( { model | page = ResetPassword { resetPasswordModel | state = ResetPassword.Form <| ResetPassword.ErrorCouldNotResetPassword } }, Cmd.none )

                        Route.ResetPasswordAuthError ->
                            ( { model | page = ResetPassword { resetPasswordModel | state = ResetPassword.Form <| ResetPassword.AuthError <| Auth.EmailError Email.Invalid } }, Cmd.none )

                        Route.ResetPasswordSuccess ->
                            ( { model | page = ResetPassword { resetPasswordModel | state = ResetPassword.Success } }, Cmd.none )

        Nothing ->
            ( { model | page = NotFound }, Cmd.none )


view : Model -> Document Msg
view model =
    let
        tokens : Tokens
        tokens =
            Language.tokens Language.FR
    in
    { title = "CoRépertoire | Demo"
    , body =
        [ layout
            [ width fill
            , height fill
            , Font.size 16
            , Font.family [ Font.typeface "Roboto", Font.sansSerif ]
            , Background.color Color.white
            ]
            (row
                [ width fill
                , height fill
                ]
                [ menu
                , pageView tokens model.device model.page
                ]
            )
        ]
    }


menu : Element Msg
menu =
    column
        [ width shrink
        , height fill
        , padding 20
        , Background.color Color.cr_blue500
        , Font.color Color.white
        , Font.size 18
        , spacing 30
        ]
        [ column [ width fill, spacing 15 ]
            [ text "Create account"
            , menuLink (Route.CreateAccount Route.CreateAccountInitial) "Initial"
            , menuLink (Route.CreateAccount Route.CreateAccountLoading) "Loading"
            , menuLink (Route.CreateAccount Route.CreateAccountError) "Error"
            , menuLink (Route.CreateAccount Route.CreateAccountSuccess) "Success"
            ]
        , column [ width fill, spacing 15 ]
            [ text "Login"
            , menuLink (Route.Login Route.LoginInitial) "Initial"
            , menuLink (Route.Login Route.LoginLoading) "Loading"
            , menuLink (Route.Login Route.LoginError) "Error"
            ]
        , column [ width fill, spacing 15 ]
            [ text "Forgot password"
            , menuLink (Route.ForgotPassword Route.ForgotPasswordInitial) "Initial"
            , menuLink (Route.ForgotPassword Route.ForgotPasswordLoading) "Loading"
            , menuLink (Route.ForgotPassword Route.ForgotPasswordError) "Error"
            , menuLink (Route.ForgotPassword Route.ForgotPasswordSuccess) "Success"
            ]
        , column [ width fill, spacing 15 ]
            [ text "Reset password"
            , menuLink (Route.ResetPassword Route.ResetPasswordInitial) "Default"
            , menuLink (Route.ResetPassword Route.ResetPasswordError) "Error"
            , menuLink (Route.ResetPassword Route.ResetPasswordAuthError) "AuthError"
            , menuLink (Route.ResetPassword Route.ResetPasswordSuccess) "Success"
            ]
        ]


menuLink : Route -> String -> Element Msg
menuLink route string =
    Route.link
        [ moveRight 20
        , Font.size 16
        , mouseOver [ Font.color Color.cr_blue200 ]
        ]
        { route = route, label = text string }


pageView : Tokens -> Device -> Page -> Element Msg
pageView tokens device page =
    case page of
        NotFound ->
            el [ width fill, height fill ] <| el [ centerX, centerY ] <| text "Not Found"

        Redirect ->
            el [ width fill, height fill ] <| el [ centerX, centerY ] <| text "..."

        Error error ->
            el [ width fill, height fill ] <| el [ centerX, centerY ] <| text error

        CreateAccount model ->
            CreateAccount.view device tokens.createAccountTokens model |> Element.map GotCreateAccountMsg

        Login model ->
            Login.view device tokens.loginTokens model |> Element.map GotLoginMsg

        ForgotPassword model ->
            ForgotPassword.view device tokens.forgotPasswordTokens model |> Element.map GotForgotPasswordMsg

        ResetPassword model ->
            ResetPassword.view device tokens.resetPasswordTokens model |> Element.map GotResetPasswordMsg


type alias Flags =
    { height : Int
    , width : Int
    }


main : Program Flags Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlChange = UrlChanged
        , onUrlRequest = ClickedLink
        }



-- subscriptions


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.batch
        [ onDevice GotDevice
        , case model.page of
            CreateAccount subModel ->
                CreateAccount.subscriptions subModel
                    |> Sub.map GotCreateAccountMsg

            ForgotPassword subModel ->
                ForgotPassword.subscriptions subModel
                    |> Sub.map GotForgotPasswordMsg

            _ ->
                Sub.none
        ]



-- responsiveness


onDevice : (Device -> msg) -> Sub msg
onDevice msg =
    onResize (\w h -> classifyDevice { width = w, height = h })
        |> Sub.map msg
