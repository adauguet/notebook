module Page.Login exposing (Model, Msg, init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Color
        , Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , none
        , padding
        , paddingXY
        , paragraph
        , px
        , rgb255
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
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


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , email = ""
    , currentPassword = ""
    , state = Default
    }


type Msg
    = DidInputEmail String
    | DidInputCurrentPassword String
    | ClickedForgotPassword
    | ClickedLogIn
    | DidLogin (Result LoginError CurrentUser)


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


view : LoginTokens -> Model -> Element Msg
view tokens model =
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
        [ paragraph
            [ Font.center
            , Font.size 24
            , Font.bold
            , Font.family
                [ Font.typeface "Montserrat"
                , Font.sansSerif
                ]
            ]
            [ el [ Font.color red ] <| text "Co"
            , el [ Font.color blue ] <| text "Répertoire"
            , el [ Font.color gray ] <| text ".com"
            ]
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
        , Input.currentPassword []
            { onChange = DidInputCurrentPassword
            , text = model.currentPassword
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.password
            , show = False
            }
        , row [ width fill ]
            [ Input.button [ paddingXY 0 10 ]
                { onPress = Just ClickedForgotPassword
                , label = text tokens.forgotPassword
                }
            , el [ alignRight ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just ClickedLogIn
                    , label = text tokens.logIn
                    }
            ]
        ]


red : Color
red =
    rgb255 235 76 99


blue : Color
blue =
    rgb255 85 191 209


gray : Color
gray =
    rgb255 67 67 78
