module Login exposing (Model, Msg, init, update, view)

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
        , row
        , spacing
        , text
        , width
        )
import Element.Input as Input
import UI


type alias Model =
    { host : String
    , email : String
    , currentPassword : String
    }


init : String -> Model
init host =
    { host = host
    , email = ""
    , currentPassword = ""
    }


type Msg
    = LoginMsgOnInputEmail String
    | LoginMsgOnInputCurrentPassword String
    | LoginMsgOnClickForgotPassword
    | LoginMsgOnClickLogIn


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
            ( model, Cmd.none )


view : Model -> Element Msg
view model =
    column [ centerX, centerY, spacing 30, width (px 350) ]
        [ text "Log in"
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
