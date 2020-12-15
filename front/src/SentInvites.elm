module SentInvites exposing (Model, Msg, init, update, view)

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
        , px
        , shrink
        , text
        , width
        )
import Element.Font as Font
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import SentInvite exposing (SentInvite)
import Task
import Time exposing (Posix)
import Tokens exposing (SentInvitesTokens)
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , invites : List SentInvite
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
    = GotInvites (Result Error (List SentInvite))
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
                                cell <| el [ centerY ] <| text <| invite.lastName ++ ", " ++ invite.firstName
                      }
                    , { header = UI.header 50 tokens.inviteDate
                      , width = shrink
                      , view =
                            \_ invite ->
                                cell <| el [ centerY, alignRight ] <| format invite.sentAt
                      }
                    ]
                }


cell : Element msg -> Element msg
cell element =
    el [ height <| px 40 ] element
