module RequestsSent exposing (Model, Msg, init, update, view)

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
        , shrink
        , text
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import Request.SentRequest exposing (SentRequest, Status(..))
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import Tokens exposing (SentRequestsTokens)
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , requests : List SentRequest
    , time : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , requests = []
      , time = Nothing
      }
    , Cmd.batch [ Api.getRequestsSend host GotRequests, Task.perform GotTime Time.now ]
    )


type Msg
    = GotRequests (Result Error (List SentRequest))
    | GotTime Posix


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotRequests (Ok requests) ->
            ( { model | requests = requests }, Cmd.none )

        GotRequests (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )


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


view : SentRequestsTokens -> Model -> Element Msg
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
            , { header = header tokens.requestDate
              , width = shrink
              , view =
                    \_ request ->
                        case request.status of
                            Created posix ->
                                cell <| el [ alignRight ] <| format posix

                            Accepted posix ->
                                cell <| el [ alignRight ] <| format posix
              }
            ]
        }
