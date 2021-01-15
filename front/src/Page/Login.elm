module Page.Login exposing
    ( LoginError(..)
    , Model
    , Msg
    , State(..)
    , init
    , subscriptions
    , update
    , view
    )

import Api
import Auth
import Browser.Events exposing (onAnimationFrameDelta)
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
        , clipX
        , column
        , el
        , fill
        , height
        , inFront
        , none
        , padding
        , paragraph
        , px
        , rgba255
        , rotate
        , row
        , spaceEvenly
        , spacing
        , text
        , width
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
import UI.Color as Color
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
    | Loading Float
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
    | GotAngle Float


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
                    ( { model | state = Loading 0 }, session, Api.login model.host auth (Result.mapError makeError >> DidLogin) )

                Err errors ->
                    ( { model | state = Error <| AuthErrors errors }, session, Cmd.none )

        DidLogin (Ok user) ->
            ( model, In user, Route.pushHome model.key Route.Contacts )

        DidLogin (Err error) ->
            ( { model | state = Error error }, session, Cmd.none )

        CheckedShowPassword isChecked ->
            ( { model | showPassword = isChecked }, session, Cmd.none )

        GotAngle angle ->
            case model.state of
                Loading step ->
                    ( { model | state = Loading <| angle + step }, session, Cmd.none )

                _ ->
                    ( model, session, Cmd.none )


view : Device -> LoginTokens -> Model -> Element Msg
view device tokens model =
    let
        overlay =
            case model.state of
                Loading angle ->
                    loadingOverlay angle

                _ ->
                    none
    in
    case device.class of
        Phone ->
            el [ width fill, height fill, Background.color Color.white, padding 20 ] <|
                column [ centerX, centerY, spacing 30, width fill, inFront overlay ]
                    (contentView tokens model)

        _ ->
            el [ width fill, height fill, Background.color Color.gray700 ] <|
                column
                    [ centerX
                    , centerY
                    , spacing 30
                    , width (px 450)
                    , Border.rounded 5
                    , UI.shadowLg
                    , padding 50
                    , Background.color Color.white
                    , clipX
                    , inFront overlay
                    ]
                    (contentView tokens model)


loadingOverlay : Float -> Element Msg
loadingOverlay angle =
    el
        [ width fill
        , height fill
        , Background.color <| rgba255 255 255 255 0.5
        ]
    <|
        UI.faIcon
            [ rotate angle
            , centerX
            , centerY
            , Font.size 24
            , Font.color Color.cr_blue500
            ]
            "fas fa-spinner"


contentView : LoginTokens -> Model -> List (Element Msg)
contentView tokens model =
    [ UI.logo 22
    , case model.state of
        Error error ->
            paragraph [ Font.color Color.red600 ] [ text <| errorDescription tokens.errors error ]

        _ ->
            none
    , column [ width fill, spacing 20 ]
        [ Input.email []
            { onChange = DidInputEmail
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.email
            }
        , column [ width fill, spacing 20 ]
            [ Input.currentPassword []
                { onChange = DidInputCurrentPassword
                , text = model.currentPassword
                , placeholder = Nothing
                , label =
                    Input.labelAbove [] <|
                        row [ width fill, spaceEvenly ]
                            [ text tokens.password
                            , Input.button [ Font.size 13, Font.color Color.cr_blue500 ]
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
        ]
    , row [ width fill ]
        [ el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedLogIn
                , label = text tokens.logIn
                }
        ]
    ]


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.state of
        Loading _ ->
            onAnimationFrameDelta (\f -> f / 4 |> degrees) |> Sub.map GotAngle

        _ ->
            Sub.none
