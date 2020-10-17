module Login exposing (Model, Msg, init, update, view)

import Api
import Auth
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
        , paddingXY
        , px
        , rgb
        , row
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Http
import UI


type alias Model =
    { host : String
    , email : String
    , currentPassword : String
    , state : State
    }


type State
    = Default
    | Error LoginError


type LoginError
    = InvalidAuth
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


init : String -> Model
init host =
    { host = host
    , email = ""
    , currentPassword = ""
    , state = Default
    }


type Msg
    = LoginMsgOnInputEmail String
    | LoginMsgOnInputCurrentPassword String
    | LoginMsgOnClickForgotPassword
    | LoginMsgOnClickLogIn
    | DidLogin (Result LoginError ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        LoginMsgOnInputEmail email ->
            ( { model | email = email }, Cmd.none )

        LoginMsgOnInputCurrentPassword currentPassword ->
            ( { model | currentPassword = currentPassword }, Cmd.none )

        LoginMsgOnClickForgotPassword ->
            ( model, Cmd.none )

        LoginMsgOnClickLogIn ->
            case Auth.makeAuth model.email model.currentPassword of
                Ok auth ->
                    ( model, Api.login model.host auth (Result.mapError makeError >> DidLogin) )

                Err _ ->
                    ( model, Cmd.none )

        DidLogin (Ok _) ->
            ( model, Cmd.none )

        DidLogin (Err error) ->
            ( { model | state = Error error }, Cmd.none )


view : Model -> Element Msg
view model =
    column [ centerX, centerY, spacing 30, width (px 350) ]
        [ text "Log in"
        , case model.state of
            Default ->
                none

            Error InvalidAuth ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An error occurred: invalid email or password."

            Error EmailNotVerified ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An error occurred: this email is not verified yet."

            Error (Other _) ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An unknown error occurred."
        , Input.email []
            { onChange = LoginMsgOnInputEmail
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Email"
            }
        , Input.currentPassword []
            { onChange = LoginMsgOnInputCurrentPassword
            , text = model.currentPassword
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Password"
            , show = False
            }
        , row [ width fill ]
            [ Input.button [ paddingXY 0 10 ]
                { onPress = Just LoginMsgOnClickForgotPassword
                , label = text "Forgot password?"
                }
            , el [ alignRight ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just LoginMsgOnClickLogIn
                    , label = text "Log in"
                    }
            ]
        ]
