module RequestsReceived exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , el
        , fill
        , indexedTable
        , none
        , paddingEach
        , paddingXY
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import List.Extra as List
import Request.ReceivedRequest exposing (ReceivedRequest, Status(..))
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
    , Cmd.batch [ Api.getRequestsReceived host GotRequests, Task.perform GotTime Time.now ]
    )


type Msg
    = GotRequests (Result Error (List ReceivedRequest))
    | GotTime Posix
    | ClickedAccept Int ReceivedRequest
    | ClickedDeny Int ReceivedRequest
    | DidAccept (Result Error ())
    | DidDeny (Result Error ())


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
            ( { model | requests = List.setAt index { request | status = Accepted } model.requests }
            , Api.acceptRequest model.host request.id DidAccept
            )

        ClickedDeny index request ->
            ( { model | requests = List.setAt index { request | status = Denied } model.requests }
            , Api.denyRequest model.host request.id DidDeny
            )

        DidAccept _ ->
            ( model, Cmd.none )

        DidDeny _ ->
            ( model, Cmd.none )


header : String -> Element msg
header string =
    el
        [ paddingXY 10 10
        , Font.color Color.gray400
        , Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
        , Border.color Color.gray300
        ]
    <|
        text string


cell : Element msg -> Element msg
cell element =
    el
        [ paddingEach
            { top = 20
            , right = 10
            , bottom = 0
            , left = 10
            }
        , width fill
        ]
        element


view : ReceivedRequestsTokens -> Model -> Element Msg
view tokens model =
    indexedTable [ width fill ]
        { data = model.requests
        , columns =
            let
                format posix =
                    model.time
                        |> Maybe.map (\time -> formatTimeIntervalRelative EN posix time)
                        |> Maybe.map text
                        |> Maybe.withDefault none
            in
            [ { header = header tokens.name
              , width = fill
              , view =
                    \_ request ->
                        cell <| text <| request.lastName ++ ", " ++ request.firstName
              }
            , { header = header tokens.receptionDate
              , width = shrink
              , view =
                    \_ request ->
                        case request.status of
                            Created posix ->
                                cell <| el [ alignRight ] <| format posix

                            Accepted ->
                                cell <| el [ alignRight ] <| text tokens.accepted

                            Denied ->
                                cell <| el [ alignRight ] <| text tokens.denied
              }
            , { header = header " "
              , width = shrink
              , view =
                    \index request ->
                        case request.status of
                            Created _ ->
                                row
                                    [ paddingEach
                                        { top = 10
                                        , right = 10
                                        , bottom = 0
                                        , left = 30
                                        }
                                    , spacing 5
                                    ]
                                    [ Input.button UI.textButtonAttributes
                                        { onPress = Just <| ClickedDeny index request
                                        , label = text tokens.deny
                                        }
                                    , Input.button UI.buttonAttributes
                                        { onPress = Just <| ClickedAccept index request
                                        , label = text tokens.accept
                                        }
                                    ]

                            Accepted ->
                                none

                            Denied ->
                                none
              }
            ]
        }
