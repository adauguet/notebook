module Page.ReceivedRequests exposing (Model, Msg, init, update, view)

import Api
import Counters exposing (Counters)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignRight
        , centerY
        , el
        , fill
        , height
        , indexedTable
        , none
        , paddingXY
        , px
        , row
        , shrink
        , spacing
        , table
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
import List.Extra as ListExtra
import RequestingUser exposing (RequestingUser, Response(..))
import Route
import String.Extra as String
import Task
import Time exposing (Posix)
import Tokens exposing (ReceivedRequestsTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , requests : List RequestingUser
    , time : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , requests = []
      , time = Nothing
      }
    , Cmd.batch
        [ Api.getReceivedRequests host GotReceivedRequests
        , Task.perform GotTime Time.now
        ]
    )


type Msg
    = GotReceivedRequests (Result Error (List RequestingUser))
    | GotTime Posix
    | ClickedAccept Int RequestingUser
    | ClickedIgnore Int RequestingUser
    | DidAccept Int
    | DidIgnore Int


update : (Msg -> parentMsg) -> (Result Error Counters -> parentMsg) -> Msg -> Model -> ( Model, Cmd parentMsg )
update toParentMsg gotCounters msg model =
    case msg of
        GotReceivedRequests (Ok requests) ->
            ( { model | requests = requests }, Cmd.none )

        GotReceivedRequests (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )

        ClickedAccept index request ->
            ( model, Api.acceptRequest model.host request.id (\_ -> DidAccept index) |> Cmd.map toParentMsg )

        ClickedIgnore index request ->
            ( model, Api.ignoreRequest model.host request.id (\_ -> DidIgnore index) |> Cmd.map toParentMsg )

        DidAccept index ->
            ( case ListExtra.getAt index model.requests of
                Just request ->
                    { model | requests = ListExtra.setAt index { request | mResponse = Just Accepted } model.requests }

                Nothing ->
                    model
            , Api.getCurrentUserCounters model.host gotCounters
            )

        DidIgnore index ->
            ( case ListExtra.getAt index model.requests of
                Just request ->
                    { model | requests = ListExtra.setAt index { request | mResponse = Just Ignored } model.requests }

                Nothing ->
                    model
            , Api.getCurrentUserCounters model.host gotCounters
            )


view : Device -> ReceivedRequestsTokens -> Model -> Element Msg
view device tokens model =
    case model.requests of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noReceivedRequests

        requests ->
            case ( device.class, device.orientation ) of
                ( Phone, Portrait ) ->
                    table
                        [ width fill
                        , Border.rounded 10
                        , Background.color Color.white
                        , Border.width 1
                        , Border.color Color.gray300
                        , paddingXY 0 20
                        ]
                        { data = requests
                        , columns =
                            [ { header = none
                              , width = fill
                              , view =
                                    \request ->
                                        el
                                            [ height <| px 40
                                            , paddingXY 20 0
                                            , width fill
                                            ]
                                        <|
                                            Route.link [ centerY ]
                                                { route = Route.Home <| Home.Route.Contact request.id
                                                , label =
                                                    row [ spacing 10 ]
                                                        [ text <| String.toUpper request.familyName
                                                        , text <| String.toTitleCase request.givenName
                                                        ]
                                                }
                              }
                            ]
                        }

                _ ->
                    indexedTable
                        [ width fill
                        , Background.color Color.white
                        , paddingXY 0 20
                        ]
                        { data = requests
                        , columns =
                            let
                                format posix =
                                    model.time
                                        |> Maybe.map (\time -> tokens.formatTimeInterval posix time)
                                        |> Maybe.map text
                                        |> Maybe.withDefault none
                            in
                            [ { header = none
                              , width = shrink
                              , view =
                                    \_ request ->
                                        UI.imageURL request.avatarURL 36 |> cell
                              }
                            , { header = none
                              , width = fill
                              , view =
                                    \_ request ->
                                        [ String.toUpper request.familyName
                                        , String.toTitleCase request.givenName
                                        ]
                                            |> String.join " "
                                            |> text
                                            |> cell
                              }
                            , { header = none
                              , width = shrink
                              , view = \_ request -> cell <| el [ centerY ] <| format request.receivedAt
                              }
                            , { header = none
                              , width = shrink
                              , view =
                                    \index request ->
                                        case request.mResponse of
                                            Just Ignored ->
                                                cell <| el [ centerY, alignRight ] <| text tokens.ignored

                                            Just Accepted ->
                                                cell <| el [ centerY, alignRight ] <| text tokens.accepted

                                            Nothing ->
                                                cell <|
                                                    row
                                                        [ spacing 5
                                                        , width fill
                                                        ]
                                                        [ Input.button UI.textButtonAttributes
                                                            { onPress = Just <| ClickedIgnore index request
                                                            , label = text tokens.ignore
                                                            }
                                                        , Input.button UI.buttonAttributes
                                                            { onPress = Just <| ClickedAccept index request
                                                            , label = text tokens.accept
                                                            }
                                                        ]
                              }
                            ]
                        }


cell : Element msg -> Element msg
cell element =
    el
        [ height <| px 40
        , paddingXY 20 0
        , width fill
        ]
        (el [ centerY ] element)
