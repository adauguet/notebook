module ForgotPassword exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , paragraph
        , text
        )
import Element.Font as Font
import Element.Input as Input
import Email
import Host exposing (Host)
import Http exposing (Error)
import Tokens exposing (ForgotPasswordTokens)
import UI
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
    | Error String


init : Host -> Model
init host =
    { host = host
    , email = ""
    , state = Initial
    }


type Msg
    = OnInputEmail String
    | ClickedSend
    | DidForgotPassword (Result Error ())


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
                    ( { model | state = Error error }, Cmd.none )

        DidForgotPassword (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidForgotPassword (Err _) ->
            ( { model | state = Error "An error occurred." }, Cmd.none )


view : ForgotPasswordTokens -> Model -> Element Msg
view tokens model =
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
                [ paragraph [] [ text tokens.anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox ]
                ]

        Error msg ->
            column UI.modalAttributes
                [ text tokens.resetYourPassword
                , el [ Font.color Color.red600 ] <| text msg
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
