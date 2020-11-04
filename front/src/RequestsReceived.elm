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
        , shrink
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Http exposing (Error)
import Language exposing (Language(..))
import Request exposing (Request)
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
            ( model, Api.acceptRequest model.host request.id DidAccept )

        ClickedDeny index request ->
            ( model, Api.denyRequest model.host request.id DidDeny )

        DidAccept _ ->
            ( model, Cmd.none )

        DidDeny _ ->
            ( model, Cmd.none )


header : String -> Element msg
header string =
    String.toUpper string
        |> text
        |> el
            [ paddingXY 10 10
            , Font.color <| rgb255 150 150 150
            ]


cell : Element msg -> Element msg
cell e =
    el [ paddingXY 10 10, width fill ] <| e


view : Model -> Element Msg
view model =
    indexedTable [ width fill ]
        { data = model.requests
        , columns =
            [ { header = header "By"
              , width = fill
              , view =
                    \_ request ->
                        cell <| text <| request.lastName ++ ", " ++ request.firstName
              }
            , { header = header "Request date"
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
            , { header = none
              , width = shrink
              , view =
                    \index request ->
                        el [ paddingEach { top = 0, right = 0, bottom = 0, left = 30 } ] <|
                            Input.button UI.buttonAttributes
                                { onPress = Just <| ClickedAccept index request
                                , label = text "Accept"
                                }
              }
            , { header = none
              , width = shrink
              , view =
                    \index request ->
                        Input.button UI.textButtonAttributes
                            { onPress = Just <| ClickedDeny index request
                            , label = text "Deny"
                            }
              }
            ]
        }
