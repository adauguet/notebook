module Search exposing (Model, Msg(..), init, update, view)

import Api
import Browser.Navigation exposing (Key)
import Debounce exposing (Debounce)
import Element
    exposing
        ( Element
        , below
        , centerX
        , centerY
        , clip
        , el
        , fill
        , focused
        , height
        , mouseOver
        , none
        , paddingXY
        , px
        , row
        , spacing
        , table
        , text
        , transparent
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Events as Events
import Element.Font as Font
import Element.Input as Input
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import Person exposing (Person(..))
import Route
import UI exposing (faIcon)
import UI.Color as Color
import UI.Color.Tailwind as Color
import UI.ContactView as UI
import User exposing (User)


type alias Model =
    { key : Key
    , host : Host
    , query : String
    , users : List User
    , debounce : Debounce String
    }


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , query = ""
    , users = []
    , debounce = Debounce.init
    }


type Msg
    = DidInputQuery String
    | ClickedClearQuery
    | GotUsers (Result Error (List User))
    | DebounceMsg Debounce.Msg
    | GotFocus
    | LoseFocus
    | ClickedUser User


debounceConfig : Debounce.Config Msg
debounceConfig =
    { strategy = Debounce.later 300
    , transform = DebounceMsg
    }


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputQuery query ->
            let
                ( debounce, cmd ) =
                    Debounce.push debounceConfig query model.debounce
            in
            ( { model | query = query, debounce = debounce }, cmd )

        ClickedClearQuery ->
            ( { model | query = "", users = [] }, Cmd.none )

        DebounceMsg subMsg ->
            let
                search query =
                    Api.searchUsers model.host query GotUsers

                ( debounce, cmd ) =
                    Debounce.update debounceConfig (Debounce.takeLast search) subMsg model.debounce
            in
            ( { model | debounce = debounce }, cmd )

        GotUsers (Err _) ->
            ( { model | users = [] }, Cmd.none )

        GotUsers (Ok users) ->
            ( { model | users = users }, Cmd.none )

        GotFocus ->
            if String.isEmpty model.query then
                ( model, Cmd.none )

            else
                let
                    ( debounce, cmd ) =
                        Debounce.push debounceConfig model.query model.debounce
                in
                ( { model | debounce = debounce }, cmd )

        LoseFocus ->
            ( { model | users = [] }, Cmd.none )

        ClickedUser user ->
            ( model, Route.push model.key <| Route.Home <| Route.Person user.id )


view : String -> Model -> Element Msg
view searchToken model =
    row
        [ spacing 5
        ]
        [ Input.text
            [ width <| px 500
            , Background.color Color.gray200
            , Border.color Color.gray200
            , Border.width 1
            , focused
                [ Background.color Color.white
                , Border.color Color.gray300
                ]
            , Events.onFocus GotFocus
            , Events.onLoseFocus LoseFocus
            , below <| results model.users
            ]
            { onChange = DidInputQuery
            , text = model.query
            , placeholder = Just <| Input.placeholder [] <| text searchToken
            , label = Input.labelHidden searchToken
            }
        , Input.button
            [ Border.rounded 100
            , height <| px 30
            , width <| px 30
            , mouseOver [ Background.color Color.gray100 ]
            , transparent (String.isEmpty model.query)
            ]
            { onPress = Just ClickedClearQuery
            , label = el [ centerX, centerY ] <| UI.faIcon [ Font.color Color.gray500 ] "fas fa-times"
            }
        ]


results : List User -> Element Msg
results users =
    table
        [ Background.color Color.white
        , Border.roundEach { topLeft = 0, topRight = 0, bottomLeft = 5, bottomRight = 5 }
        , UI.shadowLg
        , clip
        ]
        { data = users
        , columns =
            [ { header = none
              , width = fill
              , view =
                    \user ->
                        el
                            [ paddingXY 12 12
                            , mouseOver [ Background.color Color.gray200 ]
                            , Events.onMouseDown <| ClickedUser user
                            ]
                        <|
                            text <|
                                user.firstName
                                    ++ " "
                                    ++ user.lastName
              }
            ]
        }
