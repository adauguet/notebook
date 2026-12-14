module Page.Forms exposing (Model, Msg, init, modal, update, view)

import Api
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
        , column
        , el
        , fill
        , height
        , mouseOver
        , none
        , padding
        , paragraph
        , spacing
        , table
        , text
        , textColumn
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Form exposing (Form)
import Home.Route
import Host exposing (Host)
import Http
import Origin exposing (Origin)
import Page.Form.Create as Create
import Route exposing (link)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { origin : Origin
    , host : Host
    , forms : List Form
    , modal : Modal
    , currentIndex : Int
    }


type Modal
    = None
    | Create Create.Model


init : Origin -> Host -> ( Model, Cmd Msg )
init origin host =
    ( { origin = origin
      , host = host
      , forms = []
      , modal = None
      , currentIndex = -1
      }
    , Api.getForms host GotForms
    )


type Msg
    = ClickedCreate
    | GotForms (Result Http.Error (List Form))
    | GotCreateMsg Create.Msg
    | ClickedCloseCreate
    | DidCreateForm (Result Http.Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ClickedCreate ->
            ( { model | modal = Create <| Create.init model.host }, Cmd.none )

        GotForms (Ok forms) ->
            ( { model | forms = forms }, Cmd.none )

        GotForms (Err _) ->
            ( model, Cmd.none )

        GotCreateMsg subMsg ->
            case model.modal of
                None ->
                    ( model, Cmd.none )

                Create subModel ->
                    let
                        ( m, cmd ) =
                            Create.update DidCreateForm subMsg subModel
                    in
                    ( { model | modal = Create m }, cmd )

        ClickedCloseCreate ->
            ( { model | modal = None }, Cmd.none )

        DidCreateForm (Ok _) ->
            ( { model | modal = None }, Api.getForms model.host GotForms )

        DidCreateForm (Err _) ->
            ( model, Cmd.none )


view : Device -> Model -> Element Msg
view device model =
    column
        [ width fill
        , case device.class of
            Phone ->
                padding 8

            _ ->
                padding 32
        , spacing 32
        ]
        [ el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedCreate
                , label = text "Créer un formulaire"
                }
        , table [ spacing 24 ]
            { data = model.forms
            , columns =
                [ { header = none
                  , width = fill
                  , view =
                        \form ->
                            link
                                [ width fill
                                , height fill
                                , Border.glow Color.gray200 4
                                , Border.rounded 8
                                , mouseOver [ Border.glow Color.gray300 4 ]
                                ]
                                { route = Route.Home <| Home.Route.FormEdit form.id
                                , label =
                                    textColumn [ width fill, height fill, padding 24, spacing 8 ]
                                        [ paragraph [ Font.size 20, Font.bold ] [ text form.title ]
                                        , paragraph [] [ text form.message ]
                                        , paragraph [ Font.color Color.gray400 ] [ text <| String.fromInt form.count ++ " réponses" ]
                                        ]
                                }
                  }
                ]
            }
        ]


modal : Modal -> Maybe (Element Msg)
modal page =
    case page of
        None ->
            Nothing

        Create m ->
            Create.view GotCreateMsg ClickedCloseCreate m |> Just
