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
        , rgb255
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Http exposing (Error)
import Language exposing (Language(..))
import List.Extra as List
import Request exposing (Request, Status(..))
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import UI


type alias Model =
    { host : String
    , requests : List Request
    , time : Maybe Posix
    }


init : String -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , requests = []
      , time = Nothing
      }
    , Cmd.batch [ Api.getRequestsReceived host GotRequests, Task.perform GotTime Time.now ]
    )


type Msg
    = GotRequests (Result Error (List Request))
    | GotTime Posix
    | ClickedAccept Int Request
    | ClickedDeny Int Request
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
        , Font.color <| rgb255 150 150 150
        , Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
        , Border.color <| rgb255 200 200 200
        ]
    <|
        text string


cell : Element msg -> Element msg
cell e =
    el
        [ paddingEach
            { top = 20
            , right = 10
            , bottom = 0
            , left = 10
            }
        , width fill
        ]
    <|
        e


view : Model -> Element Msg
view model =
    indexedTable [ width fill ]
        { data = model.requests
        , columns =
            [ { header = header "Name"
              , width = fill
              , view =
                    \_ request ->
                        cell <| text <| request.lastName ++ ", " ++ request.firstName
              }
            , { header = header "Request sent"
              , width = shrink
              , view =
                    \_ request ->
                        cell <|
                            el [ alignRight ] <|
                                case model.time of
                                    Just time ->
                                        text <| formatTimeIntervalRelative EN request.date time

                                    Nothing ->
                                        none
              }
            , { header = header " "
              , width = shrink
              , view =
                    \index request ->
                        case request.status of
                            Pending ->
                                row
                                    [ paddingEach
                                        { top = 10
                                        , right = 10
                                        , bottom = 0
                                        , left = 30
                                        }
                                    , spacing 10
                                    ]
                                    [ Input.button UI.buttonAttributes
                                        { onPress = Just <| ClickedAccept index request
                                        , label = text "Accept"
                                        }
                                    , Input.button UI.textButtonAttributes
                                        { onPress = Just <| ClickedDeny index request
                                        , label = text "Deny"
                                        }
                                    ]

                            Accepted ->
                                el [ paddingXY 40 20 ] <| text "Accepted"

                            Denied ->
                                el [ paddingXY 40 20 ] <| text "Denied"
              }
            ]
        }
