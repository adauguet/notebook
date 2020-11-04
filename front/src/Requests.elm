module Requests exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , fill
        , indexedTable
        , none
        , text
        , width
        )
import Http exposing (Error)
import Language exposing (Language(..))
import Request exposing (Request)
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)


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
    , Cmd.batch [ Api.getRequestsSend host GotRequests, Task.perform GotTime Time.now ]
    )


type Msg
    = GotRequests (Result Error (List Request))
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


view : Model -> Element Msg
view model =
    indexedTable [ width fill ]
        { data = model.requests
        , columns =
            [ { header = text "To"
              , width = fill
              , view =
                    \_ request ->
                        text <| request.lastName ++ ", " ++ request.firstName
              }
            , { header = text "Request date"
              , width = fill
              , view =
                    \_ request ->
                        case model.time of
                            Just time ->
                                text <| formatTimeIntervalRelative EN request.date time

                            Nothing ->
                                none
              }
            ]
        }
