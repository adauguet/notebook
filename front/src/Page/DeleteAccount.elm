module Page.DeleteAccount exposing (Model, Msg, init, update, view)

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
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Route
import Tokens exposing (AuthErrorTokens, DeleteAccountTokens)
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
    | Error (List Auth.Error)


errorDescription : AuthErrorTokens -> List Auth.Error -> String
errorDescription tokens list =
    list
        |> List.map (Auth.errorDescription tokens)
        |> String.join "\n"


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
    | DidDeleteAccount (Result Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputEmail email ->
            ( { model | email = email }, Cmd.none )

        DidInputPassword password ->
            ( { model | password = password }, Cmd.none )

        ClickedConfirmDeleteAccount ->
            case Auth.make model.email model.password of
                Ok auth ->
                    ( model, Api.deleteAccount model.host auth DidDeleteAccount )

                Err errors ->
                    ( { model | state = Error errors }, Cmd.none )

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

            Error errors ->
                paragraph [ Font.color Color.red600 ] [ text <| errorDescription tokens.authErrorTokens errors ]
        , Input.email []
            { onChange = DidInputEmail >> parentMsg
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.email
            }
        , Input.newPassword []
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
