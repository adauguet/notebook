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
        , pointer
        , px
        , rgba255
        , row
        , table
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Events as Events
import Element.Extra exposing (transparent)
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
    , isSearchFocused : Bool
    }


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , query = ""
    , users = []
    , debounce = Debounce.init
    , isSearchFocused = False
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
                ( { model | isSearchFocused = True }, Cmd.none )

            else
                let
                    ( debounce, cmd ) =
                        Debounce.push debounceConfig model.query model.debounce
                in
                ( { model | isSearchFocused = True, debounce = debounce }, cmd )

        LoseFocus ->
            ( { model | isSearchFocused = False, users = [] }, Cmd.none )

        ClickedUser user ->
            ( model, Route.push model.key <| Route.Home <| Route.Person user.id )


view : String -> Model -> Element Msg
view searchToken model =
    row
        [ width <| px 500
        , Border.color Color.gray200
        , Border.width 1
        , Border.roundEach
            (if List.isEmpty model.users then
                { topLeft = 5, topRight = 5, bottomLeft = 5, bottomRight = 5 }

             else
                { topLeft = 5, topRight = 5, bottomLeft = 0, bottomRight = 0 }
            )
        , Background.color
            (if model.isSearchFocused then
                Color.white

             else
                Color.gray200
            )
        , Border.color
            (if model.isSearchFocused then
                Color.gray300

             else
                Color.gray200
            )
        , below <| results model.users
        ]
        [ el [ width <| px 50 ] <| UI.faIcon [ Font.color Color.gray500, centerX ] "fas fa-search"
        , Input.text
            [ Background.color <| rgba255 0 0 0 0
            , Border.width 0
            , focused [ Border.glow Color.white 0 ]
            , Events.onFocus GotFocus
            , Events.onLoseFocus LoseFocus
            , paddingXY 0 12
            ]
            { onChange = DidInputQuery
            , text = model.query
            , placeholder = Just <| Input.placeholder [ Font.color Color.gray500 ] <| text searchToken
            , label = Input.labelHidden searchToken
            }
        , el [ width <| px 40 ] <|
            Input.button
                [ Border.rounded 100
                , height <| px 30
                , width <| px 30
                , centerX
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
                        row
                            [ paddingXY 0 10
                            , mouseOver [ Background.color Color.gray200 ]
                            , Events.onMouseDown <| ClickedUser user
                            , pointer
                            ]
                            [ el [ width <| px 50 ] <| faIcon [ centerX, Font.color Color.gray300 ] "fas fa-user-circle fa-2x"
                            , text <| user.firstName ++ " " ++ user.lastName
                            ]
              }
            ]
        }
