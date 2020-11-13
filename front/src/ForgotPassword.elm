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
import UI
import UI.Color as UI


type alias Model =
    { host : Host
    , email : String
    , state : State
    }


type State
    = Initial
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
                    ( model, Api.forgotPassword model.host email DidForgotPassword )

                Err error ->
                    ( { model | state = Error error }, Cmd.none )

        DidForgotPassword (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidForgotPassword (Err _) ->
            ( { model | state = Error "An error occurred." }, Cmd.none )


view : Model -> Element Msg
view model =
    case model.state of
        Initial ->
            column UI.cardAttributes
                [ text "Reset your password"
                , Input.email []
                    { onChange = OnInputEmail
                    , text = model.email
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text "Email"
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedSend
                        , label = text "Reset Password"
                        }
                ]

        Success ->
            column UI.cardAttributes
                [ paragraph [] [ text "An email has been sent to reset your password. Please check your inbox." ]
                ]

        Error msg ->
            column UI.cardAttributes
                [ text "Reset your password"
                , el [ Font.color UI.red ] <| text msg
                , Input.email []
                    { onChange = OnInputEmail
                    , text = model.email
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text "Email"
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedSend
                        , label = text "Reset Password"
                        }
                ]
