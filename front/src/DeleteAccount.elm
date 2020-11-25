module DeleteAccount exposing (Model, Msg, init, subscriptions, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , none
        , paragraph
        , row
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Email
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Password exposing (Password)
import Route
import Tokens exposing (DeleteAccountTokens)
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , email : String
    , password : String
    , state : State
    }


type State
    = Default
    | Error Password.Error


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , email = ""
    , password = ""
    , state = Default
    }


type Msg
    = DidInputEmail String
    | DidInputPassword String
    | ClickedConfirmDeleteAccount
    | GotPassword Password
    | DidDeleteAccount (Result Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputEmail email ->
            ( { model | email = email }, Cmd.none )

        DidInputPassword password ->
            ( { model | password = password }, Cmd.none )

        ClickedConfirmDeleteAccount ->
            case Password.make model.email model.password of
                Ok cmd ->
                    ( model, cmd )

                Err error ->
                    ( { model | state = Error error }, Cmd.none )

        GotPassword password ->
            case Email.make model.email of
                Ok email ->
                    ( model, Api.deleteAccount model.host (Auth.Auth email password) DidDeleteAccount )

                Err _ ->
                    ( model, Cmd.none )

        DidDeleteAccount (Ok _) ->
            ( model, Route.pushHome model.key Route.Contacts )

        DidDeleteAccount (Err _) ->
            ( model, Cmd.none )


view : DeleteAccountTokens -> (Msg -> msg) -> msg -> Model -> Element msg
view tokens parentMsg clickedCancel model =
    column UI.modalAttributes
        [ row [ width fill ]
            [ text tokens.areYouAbsolutelySure
            , el [ alignRight ] <|
                Input.button UI.textButtonAttributes
                    { onPress = Just clickedCancel
                    , label = UI.faIcon [] "fas fa-times"
                    }
            ]
        , paragraph [] [ text tokens.pleaseEnterYourEmailAndPasswordToConfirm ]
        , case model.state of
            Default ->
                none

            Error error ->
                paragraph [ Font.color Color.red600 ] [ text <| tokens.passwordErrorDescription error ]
        , Input.email []
            { onChange = DidInputEmail >> parentMsg
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.email
            }
        , Input.currentPassword []
            { onChange = DidInputPassword >> parentMsg
            , text = model.password
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.password
            , show = False
            }
        , el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just <| parentMsg <| ClickedConfirmDeleteAccount
                , label = text tokens.deleteMyAccount
                }
        ]


subscriptions : Sub Msg
subscriptions =
    Password.subscription GotPassword
