module Login exposing (Model, Msg, init, subscriptions, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Element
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
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Email
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Password exposing (Password)
import Route
import Session exposing (Session(..))
import Tokens exposing (LoginTokens)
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
    = PasswordError Password.Error
    | InvalidAuth
    | EmailNotVerified
    | Other Http.Error


makeError : Http.Error -> LoginError
makeError error =
    case error of
        Http.BadStatus 400 ->
            InvalidAuth

        Http.BadStatus 403 ->
            EmailNotVerified

        _ ->
            Other error


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , email = "person19@example.com"
    , currentPassword = "abcdefghijklmnopqrstuvwxyz"
    , state = Default
    }


type Msg
    = DidInputEmail String
    | DidInputCurrentPassword String
    | ClickedForgotPassword
    | ClickedLogIn
    | DidLogin (Result LoginError CurrentUser)
    | GotPassword Password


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
            case Password.make model.email model.currentPassword of
                Ok cmd ->
                    ( model, session, cmd )

                Err error ->
                    ( { model | state = Error <| PasswordError error }, session, Cmd.none )

        GotPassword password ->
            case Email.make model.email of
                Ok email ->
                    let
                        auth =
                            Auth.Auth email password
                    in
                    ( { model | state = Default }, session, Api.login model.host auth (Result.mapError makeError >> DidLogin) )

                _ ->
                    ( { model | state = Error InvalidAuth }, session, Cmd.none )

        DidLogin (Ok user) ->
            ( model, In user, Route.pushHome model.key Route.Contacts )

        DidLogin (Err error) ->
            ( { model | state = Error error }, session, Route.pushHome model.key Route.Contacts )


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
        [ el [ centerX, Font.size 22 ] <| text tokens.title
        , case model.state of
            Default ->
                none

            Error InvalidAuth ->
                paragraph [ Font.color Color.red600 ] [ text tokens.errorInvalidEmailOrPassword ]

            Error EmailNotVerified ->
                paragraph [ Font.color Color.red600 ] [ text tokens.errorEmailNotVerified ]

            Error (PasswordError error) ->
                paragraph [ Font.color Color.red600 ] [ text <| tokens.passwordErrorDescription error ]

            Error (Other _) ->
                paragraph [ Font.color Color.red600 ] [ text tokens.errorUnknown ]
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


subscriptions : Sub Msg
subscriptions =
    Password.subscription GotPassword
