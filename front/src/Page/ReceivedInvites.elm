module Page.ReceivedInvites exposing (Model, Msg, init, update, view)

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
import InvitingUser exposing (InvitingUser, Response(..))
import List.Extra as List
import Route
import String.Extra as String
import Task
import Time exposing (Posix)
import Tokens exposing (ReceivedInvitesTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , invites : List InvitingUser
    , time : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , invites = []
      , time = Nothing
      }
    , Cmd.batch
        [ Api.getReceivedInvites host GotInvites
        , Task.perform GotTime Time.now
        ]
    )


type Msg
    = GotInvites (Result Error (List InvitingUser))
    | GotTime Posix
    | ClickedAccept Int InvitingUser
    | ClickedIgnore Int InvitingUser
    | DidAccept Int (Result Error ())
    | DidIgnore Int (Result Error ())


update : (Msg -> parentMsg) -> (Result Error Counters -> parentMsg) -> Msg -> Model -> ( Model, Cmd parentMsg )
update toParentMsg gotCounters msg model =
    case msg of
        GotInvites (Ok invites) ->
            ( { model | invites = invites }, Cmd.none )

        GotInvites (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )

        ClickedAccept index invite ->
            ( model, Api.acceptInvite model.host invite.id (DidAccept index) |> Cmd.map toParentMsg )

        ClickedIgnore index invite ->
            ( model, Api.ignoreInvite model.host invite.id (DidIgnore index) |> Cmd.map toParentMsg )

        DidAccept index _ ->
            ( case List.getAt index model.invites of
                Just invite ->
                    { model | invites = List.setAt index { invite | mResponse = Just Accepted } model.invites }

                Nothing ->
                    model
            , Api.getCurrentUserCounters model.host gotCounters
            )

        DidIgnore index _ ->
            ( case List.getAt index model.invites of
                Just invite ->
                    { model | invites = List.setAt index { invite | mResponse = Just Ignored } model.invites }

                Nothing ->
                    model
            , Api.getCurrentUserCounters model.host gotCounters
            )


view : Device -> ReceivedInvitesTokens -> Model -> Element Msg
view device tokens model =
    case model.invites of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noReceivedInvites

        invites ->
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
                        { data = invites
                        , columns =
                            [ { header = none
                              , width = fill
                              , view =
                                    \invite ->
                                        el
                                            [ height <| px 40
                                            , paddingXY 20 0
                                            , width fill
                                            ]
                                        <|
                                            Route.link [ centerY ]
                                                { route = Route.Home <| Home.Route.Person invite.id
                                                , label =
                                                    row [ spacing 10 ]
                                                        [ text <| String.toUpper invite.lastName
                                                        , text <| String.toTitleCase invite.firstName
                                                        ]
                                                }
                              }
                            ]
                        }

                _ ->
                    indexedTable
                        [ width fill
                        , Border.rounded 10
                        , Background.color Color.white
                        , Border.width 1
                        , Border.color Color.gray300
                        , paddingXY 0 20
                        ]
                        { data = invites
                        , columns =
                            let
                                format posix =
                                    model.time
                                        |> Maybe.map (\time -> tokens.formatTimeInterval posix time)
                                        |> Maybe.map text
                                        |> Maybe.withDefault none
                            in
                            [ { header = none
                              , width = fill
                              , view =
                                    \_ invite ->
                                        cell <|
                                            row [ spacing 10, centerY ]
                                                [ text <| String.toUpper invite.lastName
                                                , text <| String.toTitleCase invite.firstName
                                                ]
                              }
                            , { header = none
                              , width = shrink
                              , view = \_ invite -> cell <| el [ centerY ] <| format invite.receivedAt
                              }
                            , { header = none
                              , width = shrink
                              , view =
                                    \index invite ->
                                        case invite.mResponse of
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
                                                            { onPress = Just <| ClickedIgnore index invite
                                                            , label = text tokens.ignore
                                                            }
                                                        , Input.button UI.buttonAttributes
                                                            { onPress = Just <| ClickedAccept index invite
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
        element
