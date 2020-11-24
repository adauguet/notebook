module SentRequests exposing (Model, Msg, init, update, view)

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
        , paddingXY
        , px
        , shrink
        , text
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import SentRequest exposing (SentRequest)
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import Tokens exposing (SentRequestsTokens)
import UI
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
    , Cmd.batch [ Api.getSentRequests host GotRequests, Task.perform GotTime Time.now ]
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


view : SentRequestsTokens -> Model -> Element Msg
view tokens model =
    case model.requests of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noSentRequests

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
                                cell <| el [ centerY ] <| text <| request.lastName ++ ", " ++ request.firstName
                      }
                    , { header = UI.header 50 tokens.requestDate
                      , width = shrink
                      , view =
                            \_ request ->
                                cell <| el [ centerY, alignRight ] <| format request.sentAt
                      }
                    ]
                }


cell : Element msg -> Element msg
cell element =
    el [ height <| px 40 ] element
