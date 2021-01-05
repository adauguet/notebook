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
import Route
import String.Extra as String
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , users : List DirectoryUser
    , searchString : String
    , debounce : Debounce String
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , users = []
      , searchString = "dau"
      , debounce = Debounce.init
      }
    , Api.searchDirectory host "dau" GotUsers
    )


type Msg
    = InputSearch String
    | GotUsers (Result Error (List DirectoryUser))
    | GotDebounceMsg Debounce.Msg
    | ClickedAddContact Int DirectoryUser
    | ClickedAcceptInvite Int DirectoryUser
    | ClickedIgnoreInvite Int DirectoryUser
    | ClickedCancelInvite Int DirectoryUser
    | DidPostInvite (Result Error ())
    | DidAcceptInvite (Result Error ())
    | DidIgnoreInvite (Result Error ())
    | DidCancelInvite (Result Error ())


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

        GotUsers (Ok users) ->
            ( { model | users = users }, Cmd.none )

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
            ( { model | users = List.Extra.setAt index { user | status = Invited Nothing } model.users }
            , Api.postInvite model.host user.id DidPostInvite |> Cmd.map toParentMsg
            )

        DidPostInvite (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidPostInvite (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedAcceptInvite index user ->
            ( { model | users = List.Extra.setAt index { user | status = Contact Nothing } model.users }
            , Api.acceptInvite model.host user.id DidAcceptInvite |> Cmd.map toParentMsg
            )

        ClickedIgnoreInvite index user ->
            ( { model | users = List.Extra.setAt index { user | status = Ignored } model.users }
            , Api.ignoreInvite model.host user.id DidIgnoreInvite |> Cmd.map toParentMsg
            )

        DidAcceptInvite (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidAcceptInvite (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidIgnoreInvite (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidIgnoreInvite (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedCancelInvite index user ->
            ( { model | users = List.Extra.setAt index { user | status = User } model.users }
            , Api.cancelInvite model.host user.id DidCancelInvite |> Cmd.map toParentMsg
            )

        DidCancelInvite (Ok _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        DidCancelInvite (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )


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
                , indexedTable
                    [ Border.rounded 10
                    , paddingXY 20 5
                    , Background.color Color.white
                    , Border.width 1
                    , Border.color Color.gray300
                    , height fill
                    , width fill
                    , scrollbarY
                    ]
                    { data = model.users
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

                                                Invited _ ->
                                                    row [ spacing 10 ]
                                                        [ el [ Font.color Color.gray400 ] <| text "Invité"
                                                        , Input.button
                                                            [ paddingXY 20 10
                                                            , moveRight 20
                                                            , Border.rounded 3
                                                            , mouseOver
                                                                [ Background.color Color.gray100
                                                                ]
                                                            ]
                                                            { onPress = Just <| ClickedCancelInvite index user
                                                            , label = text "Annuler"
                                                            }
                                                        ]

                                                Inviting _ ->
                                                    row [ spacing 5 ]
                                                        [ Input.button
                                                            [ paddingXY 20 10
                                                            , Border.rounded 3
                                                            , mouseOver
                                                                [ Background.color Color.gray100
                                                                ]
                                                            ]
                                                            { onPress = Just <| ClickedIgnoreInvite index user
                                                            , label = text "Ignorer"
                                                            }
                                                        , Input.button UI.containedButtonAttributes
                                                            { onPress = Just <| ClickedAcceptInvite index user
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
        , indexedTable
            [ Border.rounded 10
            , paddingXY 20 5
            , Background.color Color.white
            , Border.width 1
            , Border.color Color.gray300
            , width fill
            , height fill
            , scrollbarY
            ]
            { data = model.users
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

                                        Invited _ ->
                                            row [ spacing 10 ]
                                                [ el [ Font.color Color.gray400 ] <| text "Invité"
                                                , Input.button
                                                    [ paddingXY 10 10
                                                    , moveRight 10
                                                    , Border.rounded 3
                                                    ]
                                                    { onPress = Just <| ClickedCancelInvite index user
                                                    , label = text "Annuler"
                                                    }
                                                ]

                                        Inviting _ ->
                                            row [ spacing 5 ]
                                                [ Input.button
                                                    [ paddingXY 20 10
                                                    , Border.rounded 3
                                                    ]
                                                    { onPress = Just <| ClickedIgnoreInvite index user
                                                    , label = text "Ignorer"
                                                    }
                                                , Input.button UI.containedButtonAttributes
                                                    { onPress = Just <| ClickedAcceptInvite index user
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
        , column [ spacing 5, width fill ] (List.indexedMap userView model.users)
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

                Invited _ ->
                    row [ spacing 10 ]
                        [ el [ Font.color Color.gray400 ] <| text "Invité"
                        , Input.button
                            [ paddingXY 10 10
                            , moveRight 10
                            , Border.rounded 3
                            ]
                            { onPress = Just <| ClickedCancelInvite index user
                            , label = text "Annuler"
                            }
                        ]

                Inviting _ ->
                    row [ spacing 5 ]
                        [ Input.button
                            [ paddingXY 20 10
                            , Border.rounded 3
                            ]
                            { onPress = Just <| ClickedIgnoreInvite index user
                            , label = text "Ignorer"
                            }
                        , Input.button UI.containedButtonAttributes
                            { onPress = Just <| ClickedAcceptInvite index user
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
