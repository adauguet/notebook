module Page.Directory exposing (Model, Msg, init, update, view)

import Api
import Counters exposing (Counters)
import Debounce exposing (Debounce)
import DirectoryUser exposing (DirectoryUser, Status(..))
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignRight
        , clipX
        , clipY
        , column
        , el
        , fill
        , height
        , indexedTable
        , mouseOver
        , moveRight
        , none
        , padding
        , paddingXY
        , px
        , row
        , scrollbarY
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Home.Route
import Host exposing (Host)
import Http exposing (Error)
import List.Extra
import Page.Directory.Invite as Invite
import Route
import String.Extra as String
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , state : State
    , searchString : String
    , debounce : Debounce String
    , mCount : Maybe Int
    }


type State
    = Initial
    | Results (List DirectoryUser)
    | Empty Invite.Model


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , state = Initial
      , searchString = ""
      , debounce = Debounce.init
      , mCount = Nothing
      }
    , Api.getUsersCount host GotUsersCount
    )


type Msg
    = InputSearch String
    | GotUsers (Result Error (List DirectoryUser))
    | GotDebounceMsg Debounce.Msg
    | ClickedAddContact Int DirectoryUser
    | ClickedAcceptRequest Int DirectoryUser
    | ClickedIgnoreRequest Int DirectoryUser
    | ClickedCancelRequest Int DirectoryUser
    | DidPostRequest (Result Error ())
    | DidAcceptRequest (Result Error ())
    | DidIgnoreRequest (Result Error ())
    | DidCancelRequest (Result Error ())
    | GotUsersCount (Result Error Int)
    | GotInviteMsg Invite.Msg


update : (Msg -> parentMsg) -> (Result Error Counters -> parentMsg) -> Msg -> Model -> ( Model, Cmd parentMsg )
update toParentMsg gotCounters msg model =
    case msg of
        InputSearch string ->
            let
                ( debounce, cmd ) =
                    Debounce.push debounceConfig string model.debounce
            in
            ( { model | searchString = string, debounce = debounce }
            , Cmd.map toParentMsg cmd
            )

        GotUsers (Ok []) ->
            ( { model | state = Empty <| Invite.init model.host }, Cmd.none )

        GotUsers (Ok users) ->
            ( { model | state = Results users }, Cmd.none )

        GotUsers (Err _) ->
            ( model, Cmd.none )

        GotDebounceMsg subMsg ->
            let
                search query =
                    Api.searchDirectory model.host query GotUsers

                ( debounce, cmd ) =
                    Debounce.update debounceConfig (Debounce.takeLast search) subMsg model.debounce
            in
            ( { model | debounce = debounce }
            , Cmd.map toParentMsg cmd
            )

        ClickedAddContact index user ->
            case model.state of
                Results users ->
                    ( { model | state = Results <| List.Extra.setAt index { user | status = RequestedUser Nothing } users }
                    , Api.postRequest model.host user.id DidPostRequest |> Cmd.map toParentMsg
                    )

                _ ->
                    ( model, Cmd.none )

        DidPostRequest (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidPostRequest (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedAcceptRequest index user ->
            case model.state of
                Results users ->
                    ( { model | state = Results <| List.Extra.setAt index { user | status = Contact Nothing } users }
                    , Api.acceptRequest model.host user.id DidAcceptRequest |> Cmd.map toParentMsg
                    )

                _ ->
                    ( model, Cmd.none )

        ClickedIgnoreRequest index user ->
            case model.state of
                Results users ->
                    ( { model | state = Results <| List.Extra.setAt index { user | status = Ignored } users }
                    , Api.ignoreRequest model.host user.id DidIgnoreRequest |> Cmd.map toParentMsg
                    )

                _ ->
                    ( model, Cmd.none )

        DidAcceptRequest (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidAcceptRequest (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidIgnoreRequest (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidIgnoreRequest (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedCancelRequest index user ->
            case model.state of
                Results users ->
                    ( { model | state = Results <| List.Extra.setAt index { user | status = User } users }
                    , Api.cancelRequest model.host user.id DidCancelRequest |> Cmd.map toParentMsg
                    )

                _ ->
                    ( model, Cmd.none )

        DidCancelRequest (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidCancelRequest (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        GotUsersCount (Ok count) ->
            ( { model | mCount = Just count }, Cmd.none )

        GotUsersCount (Err _) ->
            ( model, Cmd.none )

        GotInviteMsg subMsg ->
            case model.state of
                Empty subModel ->
                    let
                        ( m, cmd ) =
                            Invite.update subMsg subModel
                    in
                    ( { model | state = Empty m }, Cmd.map (toParentMsg << GotInviteMsg) cmd )

                _ ->
                    ( model, Cmd.none )


debounceConfig : Debounce.Config Msg
debounceConfig =
    { strategy = Debounce.later 300
    , transform = GotDebounceMsg
    }


view : Device -> Model -> Element Msg
view device model =
    case ( device.class, device.orientation ) of
        ( Phone, Landscape ) ->
            phoneViewLandscape model

        ( Phone, Portrait ) ->
            phoneViewPortrait model

        _ ->
            column [ spacing 10, width fill, clipY, height fill ]
                [ Input.text []
                    { onChange = InputSearch
                    , text = model.searchString
                    , placeholder = Just <| Input.placeholder [] <| text "Rechercher des personnes ..."
                    , label = Input.labelHidden ""
                    }
                , case model.state of
                    Initial ->
                        none

                    Results users ->
                        indexedTable
                            [ Border.rounded 10
                            , paddingXY 20 5
                            , Background.color Color.white
                            , Border.width 1
                            , Border.color Color.gray300
                            , height fill
                            , width fill
                            , scrollbarY
                            ]
                            { data = users
                            , columns =
                                [ { header = none
                                  , width = fill
                                  , view =
                                        \index user ->
                                            row
                                                [ spacing 10
                                                , width fill
                                                , Border.widthEach { top = 0, left = 0, right = 0, bottom = 1 }
                                                , Border.color Color.gray200
                                                , height <| px 50
                                                , clipX
                                                ]
                                                [ row [ spacing 10 ]
                                                    [ text <| String.toUpper user.lastName
                                                    , text <| String.toTitleCase user.firstName
                                                    ]
                                                , el [ alignRight ] <|
                                                    case user.status of
                                                        User ->
                                                            Input.button UI.containedButtonAttributes
                                                                { onPress = Just <| ClickedAddContact index user
                                                                , label = text "Ajouter"
                                                                }

                                                        RequestedUser _ ->
                                                            row [ spacing 10 ]
                                                                [ el [ Font.color Color.gray400 ] <| text "Demande envoyée"
                                                                , Input.button
                                                                    [ paddingXY 20 10
                                                                    , moveRight 20
                                                                    , Border.rounded 3
                                                                    , mouseOver
                                                                        [ Background.color Color.gray100
                                                                        ]
                                                                    ]
                                                                    { onPress = Just <| ClickedCancelRequest index user
                                                                    , label = text "Annuler"
                                                                    }
                                                                ]

                                                        RequestingUser _ ->
                                                            row [ spacing 5 ]
                                                                [ Input.button
                                                                    [ paddingXY 20 10
                                                                    , Border.rounded 3
                                                                    , mouseOver
                                                                        [ Background.color Color.gray100
                                                                        ]
                                                                    ]
                                                                    { onPress = Just <| ClickedIgnoreRequest index user
                                                                    , label = text "Ignorer"
                                                                    }
                                                                , Input.button UI.containedButtonAttributes
                                                                    { onPress = Just <| ClickedAcceptRequest index user
                                                                    , label = text "Accepter"
                                                                    }
                                                                ]

                                                        Ignored ->
                                                            el [] <| text "Ignoré"

                                                        Contact _ ->
                                                            Route.link
                                                                [ paddingXY 20 10
                                                                , moveRight 20
                                                                , Border.rounded 3
                                                                , mouseOver
                                                                    [ Background.color Color.gray100
                                                                    ]
                                                                ]
                                                                { route = Route.Home <| Home.Route.Person user.id
                                                                , label = text "Voir les coordonnées"
                                                                }
                                                ]
                                  }
                                ]
                            }

                    Empty m ->
                        Invite.view m |> Element.map GotInviteMsg
                ]


phoneViewLandscape : Model -> Element Msg
phoneViewLandscape model =
    column [ spacing 10, width fill, clipY, height fill ]
        [ Input.text []
            { onChange = InputSearch
            , text = model.searchString
            , placeholder = Just <| Input.placeholder [] <| text "Rechercher des personnes ..."
            , label = Input.labelHidden ""
            }
        , case model.state of
            Initial ->
                none

            Results users ->
                indexedTable
                    [ Border.rounded 10
                    , paddingXY 20 5
                    , Background.color Color.white
                    , Border.width 1
                    , Border.color Color.gray300
                    , width fill
                    , height fill
                    , scrollbarY
                    ]
                    { data = users
                    , columns =
                        [ { header = none
                          , width = fill
                          , view =
                                \index user ->
                                    row
                                        [ spacing 10
                                        , width fill
                                        , Border.widthEach { top = 0, left = 0, right = 0, bottom = 1 }
                                        , Border.color Color.gray200
                                        , height <| px 50
                                        , clipX
                                        ]
                                        [ row [ spacing 10 ]
                                            [ text <| String.toUpper user.lastName
                                            , text <| String.toTitleCase user.firstName
                                            ]
                                        , el [ alignRight ] <|
                                            case user.status of
                                                User ->
                                                    Input.button UI.containedButtonAttributes
                                                        { onPress = Just <| ClickedAddContact index user
                                                        , label = text "Ajouter"
                                                        }

                                                RequestedUser _ ->
                                                    row [ spacing 10 ]
                                                        [ el [ Font.color Color.gray400 ] <| text "Demande envoyée"
                                                        , Input.button
                                                            [ paddingXY 10 10
                                                            , moveRight 10
                                                            , Border.rounded 3
                                                            ]
                                                            { onPress = Just <| ClickedCancelRequest index user
                                                            , label = text "Annuler"
                                                            }
                                                        ]

                                                RequestingUser _ ->
                                                    row [ spacing 5 ]
                                                        [ Input.button
                                                            [ paddingXY 20 10
                                                            , Border.rounded 3
                                                            ]
                                                            { onPress = Just <| ClickedIgnoreRequest index user
                                                            , label = text "Ignorer"
                                                            }
                                                        , Input.button UI.containedButtonAttributes
                                                            { onPress = Just <| ClickedAcceptRequest index user
                                                            , label = text "Accepter"
                                                            }
                                                        ]

                                                Ignored ->
                                                    el [] <| text "Ignoré"

                                                Contact _ ->
                                                    Route.link
                                                        [ paddingXY 20 10
                                                        , moveRight 20
                                                        , Border.rounded 3
                                                        ]
                                                        { route = Route.Home <| Home.Route.Person user.id
                                                        , label = text "Voir les coordonnées"
                                                        }
                                        ]
                          }
                        ]
                    }

            Empty _ ->
                none
        ]


phoneViewPortrait : Model -> Element Msg
phoneViewPortrait model =
    column
        [ height fill
        , width fill
        , spacing 10
        ]
        [ Input.text []
            { onChange = InputSearch
            , text = model.searchString
            , placeholder = Just <| Input.placeholder [] <| text "Rechercher des personnes ..."
            , label = Input.labelHidden ""
            }
        , case model.state of
            Initial ->
                none

            Results users ->
                column [ spacing 5, width fill ] (List.indexedMap userView users)

            Empty m ->
                Invite.view m |> Element.map GotInviteMsg
        ]


userView : Int -> DirectoryUser -> Element Msg
userView index user =
    column
        [ spacing 20
        , padding 20
        , width fill
        , Border.rounded 10
        , Background.color Color.white
        , Border.width 1
        , Border.color Color.gray300
        ]
        [ row [ spacing 10 ]
            [ text <| String.toUpper user.lastName
            , text <| String.toTitleCase user.firstName
            ]
        , el [ alignRight ] <|
            case user.status of
                User ->
                    Input.button UI.containedButtonAttributes
                        { onPress = Just <| ClickedAddContact index user
                        , label = text "Ajouter"
                        }

                RequestedUser _ ->
                    row [ spacing 10 ]
                        [ el [ Font.color Color.gray400 ] <| text "Demande envoyée"
                        , Input.button
                            [ paddingXY 10 10
                            , moveRight 10
                            , Border.rounded 3
                            ]
                            { onPress = Just <| ClickedCancelRequest index user
                            , label = text "Annuler"
                            }
                        ]

                RequestingUser _ ->
                    row [ spacing 5 ]
                        [ Input.button
                            [ paddingXY 20 10
                            , Border.rounded 3
                            ]
                            { onPress = Just <| ClickedIgnoreRequest index user
                            , label = text "Ignorer"
                            }
                        , Input.button UI.containedButtonAttributes
                            { onPress = Just <| ClickedAcceptRequest index user
                            , label = text "Accepter"
                            }
                        ]

                Ignored ->
                    el [] <| text "Ignoré"

                Contact _ ->
                    Route.link
                        [ paddingXY 20 10
                        , moveRight 20
                        , Border.rounded 3
                        ]
                        { route = Route.Home <| Home.Route.Person user.id
                        , label = text "Voir les coordonnées"
                        }
        ]
