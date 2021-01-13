module Page.Account exposing (Model, Msg, init, modal, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( DeviceClass(..)
        , Element
        , Orientation(..)
        , column
        , fill
        , none
        , padding
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Input as Input
import Host exposing (Host)
import Page.DeleteAccount as DeleteAccount
import Tokens exposing (DeleteAccountTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , modal : Modal
    }


type Modal
    = None
    | DeleteAccount DeleteAccount.Model


init : Key -> Host -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , modal = None
      }
    , Cmd.none
    )


type Msg
    = ClickedDeleteAccount
    | DeleteAccountMsgClickedCancel
    | GotDeleteAccountMsg DeleteAccount.Msg


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ClickedDeleteAccount ->
            ( { model | modal = DeleteAccount <| DeleteAccount.init model.key model.host }
            , Cmd.none
            )

        GotDeleteAccountMsg subMsg ->
            case model.modal of
                DeleteAccount subModel ->
                    let
                        ( m, cmd ) =
                            DeleteAccount.update subMsg subModel
                    in
                    ( { model | modal = DeleteAccount m }, Cmd.map GotDeleteAccountMsg cmd )

                None ->
                    ( model, Cmd.none )

        DeleteAccountMsgClickedCancel ->
            ( { model | modal = None }, Cmd.none )


modal : DeleteAccountTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.modal of
        DeleteAccount subModel ->
            Just <| DeleteAccount.view tokens GotDeleteAccountMsg DeleteAccountMsgClickedCancel subModel

        None ->
            Nothing


view : DeleteAccountTokens -> Element Msg
view tokens =
    column
        [ Border.rounded 10
        , padding 20
        , Background.color Color.white
        , Border.width 1
        , Border.color Color.gray300
        , spacing 40
        , width fill
        ]
        [ Input.button UI.containedButtonAttributes
            { onPress = Just ClickedDeleteAccount
            , label = text tokens.deleteMyAccount
            }
        ]
