module Search exposing (Model, Msg, init, modal, update, view)

import Api
import Debounce exposing (Debounce)
import Element
    exposing
        ( Element
        , alignRight
        , below
        , centerX
        , centerY
        , clip
        , column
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
import Element.Input as Input exposing (focusedOnLoad)
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import Person exposing (Person)
import UI exposing (faIcon)
import UI.Color
import UI.Color.Tailwind as Color
import UI.ContactView as UI
import User exposing (User)
import UserDetails exposing (UserDetails)


type alias Model =
    { host : Host
    , query : String
    , users : List User
    , debounce : Debounce String
    , modal : Modal
    }


type Modal
    = None
    | User User
    | Contact UserDetails


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , query = ""
      , users = []
      , debounce = Debounce.init
      , modal = None
      }
    , Cmd.none
    )


type Msg
    = DidInputQuery String
    | ClickedClearQuery
    | GotUsers (Result Error (List User))
    | DebounceMsg Debounce.Msg
    | GotFocus
    | LoseFocus
    | ClickedUser User
    | GotPersonDetails (Result Error Person)
    | ClickedClose
    | ClickedConnect User
    | DidPostRequest (Result Error ())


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
            ( { model | users = [] }, Api.fetchPerson model.host user.id GotPersonDetails )

        GotPersonDetails (Ok (Person.User user)) ->
            ( { model | modal = User user }, Cmd.none )

        GotPersonDetails (Ok (Person.UserDetails details)) ->
            ( { model | modal = Contact details }, Cmd.none )

        GotPersonDetails (Err _) ->
            ( model, Cmd.none )

        ClickedClose ->
            ( { model | modal = None }, Cmd.none )

        ClickedConnect user ->
            ( model, Api.postRequest model.host user.id DidPostRequest )

        DidPostRequest (Ok _) ->
            ( model, Cmd.none )

        DidPostRequest (Err _) ->
            ( model, Cmd.none )


view : String -> Model -> Element Msg
view searchToken model =
    row
        [ spacing 5
        ]
        [ Input.text
            [ width <| px 500
            , Background.color Color.gray100
            , Border.color Color.gray100
            , Border.width 1
            , focused
                [ Background.color UI.Color.white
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
            { onPress = Just ClickedClearQuery, label = el [ centerX, centerY ] <| UI.faIcon [ Font.color Color.gray500 ] "fas fa-times" }
        ]


results : List User -> Element Msg
results users =
    table
        [ Background.color UI.Color.white
        , Border.rounded 5
        , UI.shadowLg
        , clip
        ]
        { data = users
        , columns =
            [ { header = none
              , width = fill
              , view =
                    \user ->
                        Input.button
                            [ paddingXY 12 12
                            , mouseOver [ Background.color Color.gray200 ]
                            , Events.onMouseDown <| ClickedUser user
                            ]
                            { onPress = Nothing
                            , label = text <| user.firstName ++ " " ++ user.lastName
                            }
              }
            ]
        }


modal : Model -> Maybe (Element Msg)
modal model =
    case model.modal of
        None ->
            Nothing

        User user ->
            Just <| userView user

        Contact details ->
            Just <| UI.contactView ClickedClose details


userView : User -> Element Msg
userView user =
    column UI.cardAttributes
        [ Input.button [ alignRight ]
            { onPress = Just ClickedClose
            , label = UI.faIcon [] "fas fa-times"
            }
        , UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , el [ centerX ] <| text <| user.firstName ++ " " ++ user.lastName
        , el [ centerX, focusedOnLoad ] <|
            Input.button UI.buttonAttributes
                { onPress = Just <| ClickedConnect user
                , label = text "Connect"
                }
        ]
