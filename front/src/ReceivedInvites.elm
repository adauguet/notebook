module ReceivedInvites exposing (Model, Msg, init, update, view)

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
import List.Extra as List
import ReceivedInvite exposing (ReceivedInvite, Response(..))
import Task
import Time exposing (Posix)
import Tokens exposing (ReceivedInvitesTokens)
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , invites : List ReceivedInvite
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
    = GotInvites (Result Error (List ReceivedInvite))
    | GotTime Posix
    | ClickedAccept Int ReceivedInvite
    | ClickedIgnore Int ReceivedInvite
    | DidAccept Int (Result Error ())
    | DidIgnore Int (Result Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotInvites (Ok invites) ->
            ( { model | invites = invites }, Cmd.none )

        GotInvites (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )

        ClickedAccept index invite ->
            ( model, Api.acceptInvite model.host invite.id (DidAccept index) )

        ClickedIgnore index invite ->
            ( model, Api.ignoreInvite model.host invite.id (DidIgnore index) )

        DidAccept index _ ->
            case List.getAt index model.invites of
                Just invite ->
                    ( { model | invites = List.setAt index { invite | mResponse = Just Accepted } model.invites }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        DidIgnore index _ ->
            case List.getAt index model.invites of
                Just invite ->
                    ( { model | invites = List.setAt index { invite | mResponse = Just Ignored } model.invites }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )


view : ReceivedInvitesTokens -> Model -> Element Msg
view tokens model =
    case model.invites of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noReceivedInvites

        invites ->
            indexedTable UI.cardAttributes
                { data = invites
                , columns =
                    let
                        format posix =
                            model.time
                                |> Maybe.map (\time -> tokens.formatTimeInterval posix time)
                                |> Maybe.map text
                                |> Maybe.withDefault none
                    in
                    [ { header = UI.header 0 tokens.name
                      , width = fill
                      , view =
                            \_ invite ->
                                el [ centerY ] <| text <| invite.lastName ++ ", " ++ invite.firstName
                      }
                    , { header = UI.header 50 tokens.receptionDate
                      , width = shrink
                      , view = \_ invite -> el [ centerY, alignRight, paddingEach { top = 0, left = 50, right = 0, bottom = 0 } ] <| format invite.receivedAt
                      }
                    , { header = UI.header 50 tokens.response
                      , width = shrink
                      , view =
                            \index invite ->
                                case invite.mResponse of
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
