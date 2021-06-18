module Page.Form.Details exposing (Model, Msg, init, modal, update, view)

import Api
import Basics.String.Extra as String
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , centerX
        , centerY
        , clip
        , clipX
        , clipY
        , column
        , el
        , fill
        , height
        , maximum
        , minimum
        , mouseOver
        , newTabLink
        , none
        , padding
        , paragraph
        , px
        , row
        , scrollbarX
        , scrollbarY
        , scrollbars
        , shrink
        , spacing
        , spacingXY
        , table
        , text
        , textColumn
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import File.Download
import Form exposing (Form)
import FormAnswer exposing (FormAnswer)
import FormData exposing (FormData)
import FormId exposing (FormId)
import Home.Route
import Host exposing (Host)
import Http
import Origin exposing (Origin)
import Page.Form.Edit as Edit
import Route
import Situation
import Tokens exposing (FormAnswerTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , origin : Origin
    , host : Host
    , mForm : Maybe Form
    , answers : List FormAnswer
    , modal : Modal
    }


type Modal
    = None
    | Edit Edit.Model
    | Delete FormId


init : Key -> Origin -> Host -> FormId -> ( Model, Cmd Msg )
init key origin host formId =
    ( { key = key
      , origin = origin
      , host = host
      , mForm = Nothing
      , answers = []
      , modal = None
      }
    , Cmd.batch
        [ Api.getFormAnswers host formId GotFormAnswers
        , Api.getForm host formId GotForm
        ]
    )


type Msg
    = GotFormAnswers (Result Http.Error (List FormAnswer))
    | GotForm (Result Http.Error Form)
    | ClickedExport FormAnswerTokens
    | ClickedEditForm
    | GotEditMsg Edit.Msg
    | ClickedCloseEdit
    | ClickedSaveEdit
    | DidPutForm FormId (Result Http.Error ())
    | ClickedDelete FormId
    | DidDeleteForm (Result Http.Error ())
    | ClickedDeleteConfirm FormId
    | ClickedDeleteCancel


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotFormAnswers (Ok answers) ->
            ( { model | answers = answers }, Cmd.none )

        GotFormAnswers (Err _) ->
            ( model, Cmd.none )

        GotForm (Ok form) ->
            ( { model | mForm = Just form }, Cmd.none )

        GotForm (Err _) ->
            ( model, Cmd.none )

        ClickedExport tokens ->
            ( model, File.Download.string "export.csv" textCSV (FormAnswer.listToCSV tokens model.answers) )

        ClickedEditForm ->
            case model.mForm of
                Just form ->
                    ( { model | modal = Edit <| Edit.init form }, Cmd.none )

                Nothing ->
                    ( model, Cmd.none )

        GotEditMsg subMsg ->
            case model.modal of
                Edit subModel ->
                    let
                        ( m, cmd ) =
                            Edit.update subMsg subModel
                    in
                    ( { model | modal = Edit m }, Cmd.map GotEditMsg cmd )

                _ ->
                    ( model, Cmd.none )

        ClickedCloseEdit ->
            ( { model | modal = None }, Cmd.none )

        ClickedSaveEdit ->
            case model.modal of
                Edit subModel ->
                    if String.isEmpty subModel.title then
                        ( { model | modal = Edit { subModel | error = Just Edit.TitleIsEmpty } }, Cmd.none )

                    else if String.isEmpty subModel.message then
                        ( { model | modal = Edit { subModel | error = Just Edit.MessageIsEmpty } }, Cmd.none )

                    else
                        case model.mForm of
                            Just form ->
                                ( model, Api.putForm model.host form.id (FormData subModel.title subModel.message) (DidPutForm form.id) )

                            Nothing ->
                                ( model, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        DidPutForm id (Ok _) ->
            ( { model | modal = None }, Api.getForm model.host id GotForm )

        DidPutForm _ (Err _) ->
            case model.modal of
                Edit subModel ->
                    ( { model | modal = Edit { subModel | error = Just Edit.Network } }, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        ClickedDelete id ->
            ( { model | modal = Delete id }, Cmd.none )

        DidDeleteForm (Ok _) ->
            ( model, Route.push model.key <| Route.Home Home.Route.Forms )

        DidDeleteForm (Err _) ->
            ( model, Cmd.none )

        ClickedDeleteConfirm id ->
            ( { model | modal = None }, Api.deleteForm model.host id DidDeleteForm )

        ClickedDeleteCancel ->
            ( { model | modal = None }, Cmd.none )


textCSV : String
textCSV =
    "text/csv"


view : FormAnswerTokens -> Model -> Element Msg
view tokens model =
    case model.mForm of
        Just form ->
            formView tokens model.origin form model.answers

        Nothing ->
            none


formView : FormAnswerTokens -> Origin -> Form -> List FormAnswer -> Element Msg
formView tokens origin form answers =
    column
        [ width fill
        , height fill
        , clipX
        , padding 8
        , spacing 48

        -- , Element.explain Debug.todo
        ]
        [ column [ width fill, spacing 16 ]
            [ textColumn [ width fill, spacing 16 ]
                [ paragraph [ Font.size 20, Font.bold ] [ text form.title ]
                , paragraph [ Font.size 18 ] [ text form.message ]
                ]
            , Input.button [ Font.color Color.cr_blue500 ] { onPress = Just ClickedEditForm, label = text "Modifier" }
            ]
        , column [ width fill, spacing 16 ]
            [ el [ Font.size 20, Font.bold ] <| text "Lien de partage"
            , textColumn []
                [ paragraph []
                    [ newTabLink [ Font.color Color.cr_blue500, Font.medium, mouseOver [ Font.color Color.cr_blue550 ] ]
                        { url = Form.link form origin
                        , label = text <| Form.link form origin
                        }
                    ]
                ]
            ]
        , column
            [ width fill

            -- , clipX
            -- , height fill
            , spacing 16
            ]
            [ row [ width fill ]
                [ el [ Font.size 20, Font.bold ] <| text "Réponses"
                , let
                    exportButton title =
                        Input.button
                            [ alignRight
                            , Font.color Color.cr_blue500
                            , mouseOver [ Font.color Color.cr_blue550 ]
                            ]
                            { onPress = Just <| ClickedExport tokens
                            , label = text title
                            }
                  in
                  case List.length answers of
                    0 ->
                        none

                    1 ->
                        exportButton "Exporter 1 réponse"

                    n ->
                        exportButton <| "Exporter " ++ String.fromInt n ++ " réponses"
                ]
            , case answers of
                [] ->
                    el [ Font.color Color.gray400 ] <| text "Vous n'avez pas encore de réponses."

                list ->
                    answersView tokens list
            ]
        , column [ width fill ]
            [ Input.button []
                { onPress = Just <| ClickedDelete form.id
                , label =
                    el
                        [ Font.color Color.red500
                        , mouseOver [ Font.color Color.red600 ]
                        ]
                    <|
                        text "Supprimer ce formulaire"
                }
            ]
        ]


answersView : FormAnswerTokens -> List FormAnswer -> Element Msg
answersView tokens answers =
    let
        headerAttributes =
            [ Font.color Color.gray400 ]
    in
    table
        [ spacing 16
        , width fill
        , Element.explain Debug.todo
        ]
        { data = answers
        , columns =
            [ { header = el headerAttributes <| text "Prénom"
              , width = shrink
              , view = \answer -> text <| Situation.firstNames tokens.formatFirstNames answer.situation
              }
            , { header = el headerAttributes <| text "Nom"
              , width = shrink
              , view = \answer -> text answer.lastName
              }
            , { header = el headerAttributes <| text "Adresse"
              , width = shrink
              , view = \answer -> text answer.address.street
              }
            , { header = none
              , width = shrink
              , view = \answer -> text <| answer.address.streetLine2
              }
            , { header = el headerAttributes <| text "Code postal"
              , width = shrink
              , view = \answer -> el [ Font.alignRight ] <| text <| answer.address.postalCode
              }
            , { header = el headerAttributes <| text "Ville"
              , width = shrink
              , view = \answer -> text <| answer.address.city
              }
            , { header = el headerAttributes <| text "Pays"
              , width = shrink
              , view = \answer -> text <| answer.address.country
              }
            ]
        }


modal : Model -> Maybe (Element Msg)
modal model =
    case model.modal of
        None ->
            Nothing

        Edit m ->
            Just <| Edit.view GotEditMsg ClickedCloseEdit ClickedSaveEdit m

        Delete id ->
            Just <| deleteView id


deleteView : FormId -> Element Msg
deleteView id =
    column
        [ padding 48
        , spacing 24
        , centerX
        , Border.rounded 5
        , centerY
        , Background.color Color.white
        ]
        [ textColumn [ spacing 16 ]
            [ paragraph [ Font.size 20, Font.bold ] [ text "Êtes-vous sûr de vouloir supprimer ce formulaire ?" ]
            , paragraph [] [ text "Toutes les réponses seront perdues. Cette opération est irréversible." ]
            ]
        , row [ alignRight, spacing 8 ]
            [ Input.button UI.textButtonAttributes
                { onPress = Just ClickedDeleteCancel
                , label = text "Annuler"
                }
            , Input.button UI.destructiveButtonAttributes
                { onPress = Just <| ClickedDeleteConfirm id
                , label = text "Supprimer"
                }
            ]
        ]
