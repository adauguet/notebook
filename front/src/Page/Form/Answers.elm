module Page.Form.Answers exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , padding
        , shrink
        , spacingXY
        , table
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import File.Download
import FormAnswer exposing (FormAnswer)
import FormId exposing (FormId)
import Host exposing (Host)
import Http
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    List FormAnswer


init : Host -> FormId -> ( Model, Cmd Msg )
init host uuid =
    ( []
    , Cmd.batch
        [ Api.getFormAnswers host uuid GotFormAnswers
        ]
    )


type Msg
    = GotFormAnswers (Result Http.Error (List FormAnswer))
    | ClickedExport


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotFormAnswers (Ok answers) ->
            ( answers, Cmd.none )

        GotFormAnswers (Err error) ->
            let
                _ =
                    Debug.log "error" error
            in
            ( model, Cmd.none )

        ClickedExport ->
            ( model, File.Download.string ("export" ++ ".csv") "text/csv" (FormAnswer.listToCSV model) )


view : Model -> Element Msg
view answers =
    let
        headerAttributes =
            [ Font.color Color.gray400 ]
    in
    column [ width fill ]
        [ Input.button (alignRight :: UI.buttonAttributes)
            { onPress = Just ClickedExport
            , label = text "Exporter"
            }
        , table [ spacingXY 32 16, padding 8 ]
            { data = answers
            , columns =
                [ { header = el headerAttributes <| text "Nom"
                  , width = shrink
                  , view =
                        \answer ->
                            text answer.name
                  }
                , { header = el headerAttributes <| text "Adresse"
                  , width = shrink
                  , view =
                        \answer ->
                            text <| answer.address.street
                  }
                , { header = el headerAttributes <| text "Ligne 2"
                  , width = shrink
                  , view =
                        \answer ->
                            text <| answer.address.streetLine2
                  }
                , { header = el headerAttributes <| text "Code postal"
                  , width = shrink
                  , view =
                        \answer ->
                            text <| answer.address.postalCode
                  }
                , { header = el headerAttributes <| text "Ville"
                  , width = shrink
                  , view =
                        \answer ->
                            text <| answer.address.city
                  }
                , { header = el headerAttributes <| text "Pays"
                  , width = shrink
                  , view =
                        \answer ->
                            text <| answer.address.country
                  }
                ]
            }
        ]
