module Page.InvitedUsers exposing (Model, Msg, init, update, view)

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
        , paddingXY
        , px
        , shrink
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Host exposing (Host)
import Http exposing (Error)
import InvitedUser exposing (InvitedUser)
import Language exposing (Language(..))
import Task
import Time exposing (Posix)
import Tokens exposing (SentInvitesTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , invites : List InvitedUser
    , time : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , invites = []
      , time = Nothing
      }
    , Cmd.batch [ Api.getSentInvites host GotInvites, Task.perform GotTime Time.now ]
    )


type Msg
    = GotInvites (Result Error (List InvitedUser))
    | GotTime Posix


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotInvites (Ok invites) ->
            ( { model | invites = invites }, Cmd.none )

        GotInvites (Err _) ->
            ( model, Cmd.none )

        GotTime time ->
            ( { model | time = Just time }, Cmd.none )


view : SentInvitesTokens -> Model -> Element Msg
view tokens model =
    case model.invites of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noSentInvites

        invites ->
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
                    [ { header = UI.header tokens.name
                      , width = fill
                      , view =
                            \_ invite ->
                                cell <| el [ centerY ] <| text <| invite.lastName ++ ", " ++ invite.firstName
                      }
                    , { header = UI.header tokens.inviteDate
                      , width = shrink
                      , view =
                            \_ invite ->
                                cell <| el [ centerY, alignRight ] <| format invite.sentAt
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
