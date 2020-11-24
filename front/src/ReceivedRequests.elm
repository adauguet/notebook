module ReceivedRequests exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , centerY
        , el
        , fill
        , height
        , indexedTable
        , none
        , paddingEach
        , px
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import List.Extra as List
import ReceivedRequest exposing (ReceivedRequest, Response(..))
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import Tokens exposing (ReceivedRequestsTokens)
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , requests : List ReceivedRequest
    , time : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , requests = []
      , time = Nothing
      }
    , Cmd.batch
        [ Api.getReceivedRequests host GotRequests
        , Task.perform GotTime Time.now
        ]
    )


type Msg
    = GotRequests (Result Error (List ReceivedRequest))
    | GotTime Posix
    | ClickedAccept Int ReceivedRequest
    | ClickedIgnore Int ReceivedRequest
    | DidAccept Int (Result Error ())
    | DidIgnore Int (Result Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotRequests (Ok requests) ->
            ( { model | requests = requests }, Cmd.none )

        GotRequests (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )

        ClickedAccept index request ->
            ( model, Api.acceptRequest model.host request.id (DidAccept index) )

        ClickedIgnore index request ->
            ( model, Api.ignoreRequest model.host request.id (DidIgnore index) )

        DidAccept index _ ->
            case List.getAt index model.requests of
                Just request ->
                    ( { model | requests = List.setAt index { request | mResponse = Just Accepted } model.requests }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        DidIgnore index _ ->
            case List.getAt index model.requests of
                Just request ->
                    ( { model | requests = List.setAt index { request | mResponse = Just Ignored } model.requests }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )


view : ReceivedRequestsTokens -> Model -> Element Msg
view tokens model =
    case model.requests of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noReceivedRequests

        requests ->
            indexedTable UI.cardAttributes
                { data = requests
                , columns =
                    let
                        format posix =
                            model.time
                                |> Maybe.map (\time -> formatTimeIntervalRelative EN posix time)
                                |> Maybe.map text
                                |> Maybe.withDefault none
                    in
                    [ { header = UI.header 0 tokens.name
                      , width = fill
                      , view =
                            \_ request ->
                                el [ centerY ] <| text <| request.lastName ++ ", " ++ request.firstName
                      }
                    , { header = UI.header 50 tokens.receptionDate
                      , width = shrink
                      , view = \_ request -> el [ centerY, alignRight, paddingEach { top = 0, left = 50, right = 0, bottom = 0 } ] <| format request.receivedAt
                      }
                    , { header = UI.header 50 tokens.response
                      , width = shrink
                      , view =
                            \index request ->
                                case request.mResponse of
                                    Just Ignored ->
                                        el
                                            [ height <| px 40
                                            , width fill
                                            , paddingEach { top = 0, left = 50, right = 0, bottom = 0 }
                                            ]
                                            (el [ centerY, alignRight ] <|
                                                text tokens.ignored
                                            )

                                    Just Accepted ->
                                        el
                                            [ height <| px 40
                                            , width fill
                                            , paddingEach { top = 0, left = 50, right = 0, bottom = 0 }
                                            ]
                                            (el [ centerY, alignRight ] <|
                                                text tokens.accepted
                                            )

                                    Nothing ->
                                        row
                                            [ spacing 5
                                            , height <| px 40
                                            , width fill
                                            , paddingEach { top = 0, left = 50, right = 0, bottom = 0 }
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
