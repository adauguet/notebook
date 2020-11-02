module Home exposing (Model, Msg, init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , inFront
        , none
        , padding
        , paragraph
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Input as Input
import Email_ as Email
import Http exposing (Error)
import Password
import Route
import Session exposing (Session(..))
import UI
import User exposing (User)


type alias Model =
    { key : Key
    , host : String
    , state : State
    , email : String
    , password : String
    , user : User
    }


init : Key -> String -> User -> Model
init key host user =
    { key = key
    , host = host
    , state = Initial
    , email = ""
    , password = ""
    , user = user
    }


type State
    = Initial
    | Delete


type Msg
    = ClickedLogout
    | DidLogout (Result Error ())
    | ClickedDeleteAccount
    | DidDeleteAccount (Result Error ())
    | DidInputEmail String
    | DidInputPassword String
    | ClickedConfirmDeleteAccount
    | ClickedCancel


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host DidLogout )

        DidLogout _ ->
            ( model, Out, Route.push model.key Route.Home )

        ClickedDeleteAccount ->
            ( { model | state = Delete }, session, Cmd.none )

        DidDeleteAccount (Ok _) ->
            ( model, Out, Route.push model.key Route.Home )

        DidDeleteAccount (Err _) ->
            ( model, Out, Route.push model.key Route.Home )

        DidInputEmail email ->
            ( { model | email = email }, session, Cmd.none )

        DidInputPassword password ->
            ( { model | password = password }, session, Cmd.none )

        ClickedConfirmDeleteAccount ->
            case ( Email.make model.email, Password.make model.password ) of
                ( Ok email, Ok password ) ->
                    let
                        auth =
                            Auth.Auth email password
                    in
                    ( model, session, Api.deleteAccount model.host auth DidDeleteAccount )

                _ ->
                    ( model, session, Cmd.none )

        ClickedCancel ->
            ( { model | state = Initial }, session, Cmd.none )


view : Model -> Element Msg
view model =
    let
        modal_ =
            case model.state of
                Initial ->
                    none

                Delete ->
                    modal model
    in
    column [ width fill, height fill, padding 10, inFront modal_ ]
        [ row [ alignRight, spacing 10 ]
            [ Input.button UI.buttonAttributes
                { onPress = Just ClickedDeleteAccount
                , label = text "Delete account"
                }
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedLogout
                , label = text "Log out"
                }
            ]
        , column [ height fill, width fill ]
            [ el
                [ centerX
                , centerY
                ]
              <|
                text <|
                    "Bienvenue "
                        ++ model.user.firstName
                        ++ " !"
            ]
        ]


modal : Model -> Element Msg
modal model =
    el
        [ width fill
        , height fill
        , Background.color UI.foo
        ]
    <|
        column UI.cardAttributes
            [ row [ width fill ]
                [ text "Are your absolutely sure?"
                , el [ alignRight ] <|
                    Input.button UI.textButtonAttributes
                        { onPress = Just ClickedCancel
                        , label = text "X"
                        }
                ]
            , paragraph [] [ text "Please enter your email and password to confirm." ]
            , Input.email []
                { onChange = DidInputEmail
                , text = model.email
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text "Email"
                }
            , Input.currentPassword []
                { onChange = DidInputPassword
                , text = model.password
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text "Password"
                , show = False
                }
            , el [ alignRight ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just ClickedConfirmDeleteAccount
                    , label = text "Delete my account"
                    }
            ]
