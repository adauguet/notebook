module Page.Login exposing (Model, Msg, init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , minimum
        , none
        , padding
        , paragraph
        , px
        , row
        , spaceEvenly
        , spacing
        , spacingXY
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input exposing (defaultCheckbox)
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Route
import Session exposing (Session(..))
import Tokens exposing (LoginErrorTokens, LoginTokens)
import UI
import UI.Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , email : String
    , currentPassword : String
    , state : State
    , showPassword : Bool
    }


type State
    = Default
    | Error LoginError


type LoginError
    = AuthErrors (List Auth.Error)
    | InvalidAuth
    | EmailNotVerified
    | Network Http.Error


errorDescription : LoginErrorTokens -> LoginError -> String
errorDescription tokens error =
    case error of
        AuthErrors errors ->
            errors
                |> List.map (Auth.errorDescription tokens.authErrorTokens)
                |> String.join "\n"

        InvalidAuth ->
            tokens.errorInvalidEmailOrPassword

        EmailNotVerified ->
            tokens.errorEmailNotVerified

        Network _ ->
            tokens.errorUnknown


makeError : Http.Error -> LoginError
makeError error =
    case error of
        Http.BadStatus 400 ->
            InvalidAuth

        Http.BadStatus 403 ->
            EmailNotVerified

        e ->
            Network e


init : Key -> Host -> { email : String, password : String } -> Model
init key host { email, password } =
    { key = key
    , host = host
    , email = email
    , currentPassword = password
    , state = Default
    , showPassword = False
    }


type Msg
    = DidInputEmail String
    | DidInputCurrentPassword String
    | ClickedForgotPassword
    | ClickedLogIn
    | DidLogin (Result LoginError CurrentUser)
    | CheckedShowPassword Bool


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        DidInputEmail email ->
            ( { model | email = email }, session, Cmd.none )

        DidInputCurrentPassword currentPassword ->
            ( { model | currentPassword = currentPassword }, session, Cmd.none )

        ClickedForgotPassword ->
            ( model, session, Route.push model.key Route.ForgotPassword )

        ClickedLogIn ->
            case Auth.make model.email model.currentPassword of
                Ok auth ->
                    ( { model | state = Default }, session, Api.login model.host auth (Result.mapError makeError >> DidLogin) )

                Err errors ->
                    ( { model | state = Error <| AuthErrors errors }, session, Cmd.none )

        DidLogin (Ok user) ->
            ( model, In user, Route.pushHome model.key Route.Contacts )

        DidLogin (Err error) ->
            ( { model | state = Error error }, session, Cmd.none )

        CheckedShowPassword isChecked ->
            ( { model | showPassword = isChecked }, session, Cmd.none )


view : Device -> LoginTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView tokens model

        _ ->
            el
                [ width fill
                , height fill
                , Background.color Color.gray700
                , Font.letterSpacing 0
                ]
            <|
                column
                    [ centerX
                    , centerY
                    , spacing 30
                    , width (px 450)
                    , Border.rounded 5
                    , UI.shadowLg
                    , padding 50
                    , Background.color UI.Color.white
                    ]
                    [ UI.logo 22
                    , case model.state of
                        Default ->
                            none

                        Error error ->
                            paragraph [ Font.color Color.red600 ] [ text <| errorDescription tokens.errors error ]
                    , Input.email []
                        { onChange = DidInputEmail
                        , text = model.email
                        , placeholder = Nothing
                        , label = Input.labelAbove [] <| text tokens.email
                        }
                    , column [ width fill, spacing 10 ]
                        [ Input.currentPassword []
                            { onChange = DidInputCurrentPassword
                            , text = model.currentPassword
                            , placeholder = Nothing
                            , label =
                                Input.labelAbove [] <|
                                    row [ width fill, spaceEvenly ]
                                        [ text tokens.password
                                        , Input.button [ Font.size 13, Font.color UI.blue ]
                                            { onPress = Just ClickedForgotPassword
                                            , label = text tokens.forgotPassword
                                            }
                                        ]
                            , show = model.showPassword
                            }
                        , Input.checkbox []
                            { onChange = CheckedShowPassword
                            , icon = defaultCheckbox
                            , checked = model.showPassword
                            , label = Input.labelRight [] <| text "Afficher le mot de passe"
                            }
                        ]
                    , row [ width fill ]
                        [ el [ alignRight ] <|
                            Input.button UI.buttonAttributes
                                { onPress = Just ClickedLogIn
                                , label = text tokens.logIn
                                }
                        ]
                    ]


phoneView : LoginTokens -> Model -> Element Msg
phoneView tokens model =
    el
        [ width fill
        , height fill
        , Background.color UI.Color.white
        , padding 20
        , Font.letterSpacing 0
        ]
    <|
        column
            [ centerX
            , centerY
            , spacing 30
            , width fill
            ]
            [ UI.logo 22
            , case model.state of
                Default ->
                    none

                Error error ->
                    paragraph [ Font.color Color.red600 ] [ text <| errorDescription tokens.errors error ]
            , wrappedRow [ width fill, spacingXY 20 30 ]
                [ Input.email [ width <| minimum 200 <| fill ]
                    { onChange = DidInputEmail
                    , text = model.email
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.email
                    }
                , column [ width fill, spacing 10 ]
                    [ Input.currentPassword [ width <| minimum 200 <| fill ]
                        { onChange = DidInputCurrentPassword
                        , text = model.currentPassword
                        , placeholder = Nothing
                        , label =
                            Input.labelAbove [] <|
                                row [ width fill, spaceEvenly ]
                                    [ text tokens.password
                                    , Input.button [ Font.size 13, Font.color UI.blue ]
                                        { onPress = Just ClickedForgotPassword
                                        , label = text tokens.forgotPassword
                                        }
                                    ]
                        , show = False
                        }
                    , Input.checkbox []
                        { onChange = CheckedShowPassword
                        , icon = defaultCheckbox
                        , checked = model.showPassword
                        , label = Input.labelRight [] <| text "Afficher le mot de passe"
                        }
                    ]
                ]
            , row [ width fill, spacingXY 20 5 ]
                [ el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedLogIn
                        , label = text tokens.logIn
                        }
                ]
            ]
