module Page.SentRequests exposing (Model, Msg, init, update, view)

import Api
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
import Element.Font as Font
import Home.Route
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import RequestedUser exposing (RequestedUser)
import Route
import String.Extra as String
import Task
import Time exposing (Posix)
import Tokens exposing (SentRequestsTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , requests : List RequestedUser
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
    = GotRequests (Result Error (List RequestedUser))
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


view : Device -> SentRequestsTokens -> Model -> Element Msg
view device tokens model =
    case model.requests of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noSentRequests

        requests ->
            case ( device.class, device.orientation ) of
                ( Phone, Portrait ) ->
                    table
                        [ width fill
                        , Background.color Color.white
                        , paddingXY 10 10
                        ]
                        { data = requests
                        , columns =
                            [ { header = none
                              , width = fill
                              , view =
                                    \user ->
                                        el [ height <| px 40 ] <|
                                            Route.link
                                                [ centerY
                                                , paddingXY 20 0
                                                , width fill
                                                ]
                                                { route = Route.Home <| Home.Route.Contact user.id
                                                , label =
                                                    row [ spacing 10 ]
                                                        [ text <| String.toUpper user.familyName
                                                        , text <| String.toTitleCase user.givenName
                                                        ]
                                                }
                              }
                            ]
                        }

                _ ->
                    table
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
                                    \user ->
                                        UI.imageURL user.avatarURL 36
                                            |> cell
                              }
                            , { header = none
                              , width = fill
                              , view =
                                    \user ->
                                        [ String.toUpper user.familyName
                                        , String.toTitleCase user.givenName
                                        ]
                                            |> String.join " "
                                            |> text
                                            |> cell
                              }
                            , { header = none
                              , width = shrink
                              , view =
                                    \user ->
                                        cell <| el [ centerY, alignRight ] <| format user.sentAt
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
