module Page.ForgotPassword exposing (Model, Msg, init, update, view)

import Api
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
        , padding
        , paragraph
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Element.Input as Input
import Email
import Host exposing (Host)
import Http
import Tokens exposing (ForgotPasswordErrorTokens, ForgotPasswordTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , email : String
    , state : State
    }


type State
    = Initial
    | Loading
    | Success
    | Error Error


type Error
    = Email Email.Error
    | Network Http.Error


errorDescription : ForgotPasswordErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        Email e ->
            Email.errorDescription tokens.email e

        Network _ ->
            tokens.network


init : Host -> Model
init host =
    { host = host
    , email = ""
    , state = Initial
    }


type Msg
    = OnInputEmail String
    | ClickedSend
    | DidForgotPassword (Result Http.Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        OnInputEmail email ->
            ( { model | email = email }, Cmd.none )

        ClickedSend ->
            case Email.make model.email of
                Ok email ->
                    ( { model | state = Loading }, Api.forgotPassword model.host email DidForgotPassword )

                Err error ->
                    ( { model | state = Error <| Email error }, Cmd.none )

        DidForgotPassword (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidForgotPassword (Err error) ->
            ( { model | state = Error <| Network error }, Cmd.none )


view : Device -> ForgotPasswordTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView tokens model

        _ ->
            case model.state of
                Initial ->
                    column UI.modalAttributes
                        [ text tokens.resetYourPassword
                        , Input.email []
                            { onChange = OnInputEmail
                            , text = model.email
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.email
                            }
                        , el [ alignRight ] <|
                            Input.button UI.buttonAttributes
                                { onPress = Just ClickedSend
                                , label = text tokens.resetPassword
                                }
                        ]

                Loading ->
                    column UI.modalAttributes
                        [ text tokens.resettingYourPassword ]

                Success ->
                    column UI.modalAttributes
                        [ paragraph [] [ text tokens.emailSent ]
                        ]

                Error error ->
                    column UI.modalAttributes
                        [ text tokens.resetYourPassword
                        , el [ Font.color Color.red600 ] <| text <| errorDescription tokens.errors error
                        , Input.email []
                            { onChange = OnInputEmail
                            , text = model.email
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.email
                            }
                        , el [ alignRight ] <|
                            Input.button UI.buttonAttributes
                                { onPress = Just ClickedSend
                                , label = text tokens.resetPassword
                                }
                        ]


phoneView : ForgotPasswordTokens -> Model -> Element Msg
phoneView tokens model =
    case model.state of
        Initial ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width fill, padding 20 ]
                    [ UI.logo 22
                    , text tokens.resetYourPassword
                    , Input.email []
                        { onChange = OnInputEmail
                        , text = model.email
                        , placeholder = Nothing
                        , label = Input.labelAbove [] <| text tokens.email
                        }
                    , el [ alignRight ] <|
                        Input.button UI.buttonAttributes
                            { onPress = Just ClickedSend
                            , label = text tokens.resetPassword
                            }
                    ]

        Loading ->
            column UI.modalAttributes
                [ text tokens.resettingYourPassword ]

        Success ->
            column UI.modalAttributes
                [ paragraph [] [ text tokens.emailSent ]
                ]

        Error error ->
            column UI.modalAttributes
                [ text tokens.resetYourPassword
                , el [ Font.color Color.red600 ] <| text <| errorDescription tokens.errors error
                , Input.email []
                    { onChange = OnInputEmail
                    , text = model.email
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.email
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedSend
                        , label = text tokens.resetPassword
                        }
                ]
