module Page.Forms exposing (Model, Msg, init, modal, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , centerY
        , column
        , el
        , fill
        , height
        , indexedTable
        , mouseOver
        , newTabLink
        , none
        , padding
        , paragraph
        , pointer
        , px
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Events exposing (onMouseEnter, onMouseLeave)
import Element.Font as Font
import Element.Input as Input
import Form exposing (Form)
import Home.Route
import Host exposing (Host)
import Http
import Origin exposing (Origin)
import Page.Form.Create as Create
import Route exposing (link)
import Tokens exposing (FormsTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { origin : Origin
    , host : Host
    , forms : List Form
    , page : Page
    , currentIndex : Int
    }


type Page
    = List
    | Create Create.Model


init : Origin -> Host -> ( Model, Cmd Msg )
init origin host =
    ( { origin = origin
      , host = host
      , forms = []
      , page = List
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
    | DidEnterRow Int
    | DidLeaveRow


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ClickedCreate ->
            ( { model | page = Create <| Create.init model.host }, Cmd.none )

        GotForms (Ok forms) ->
            ( { model | forms = forms }, Cmd.none )

        GotForms (Err _) ->
            ( model, Cmd.none )

        GotCreateMsg subMsg ->
            case model.page of
                List ->
                    ( model, Cmd.none )

                Create subModel ->
                    let
                        ( m, cmd ) =
                            Create.update DidCreateForm subMsg subModel
                    in
                    ( { model | page = Create m }, cmd )

        ClickedCloseCreate ->
            ( { model | page = List }, Cmd.none )

        DidCreateForm (Ok _) ->
            ( model, Cmd.none )

        DidCreateForm (Err _) ->
            ( model, Cmd.none )

        DidEnterRow index ->
            ( { model | currentIndex = index }, Cmd.none )

        DidLeaveRow ->
            ( { model | currentIndex = -1 }, Cmd.none )


view : FormsTokens -> Model -> Element Msg
view _ model =
    column [ spacing 16, width fill ]
        [ el [ alignRight, padding 16 ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedCreate
                , label = text "Créer un formulaire"
                }
        , indexedTable
            [ Border.widthEach { bottom = 0, left = 0, right = 0, top = 1 }
            , Border.color Color.gray300
            ]
            { data = model.forms
            , columns =
                [ { header = none
                  , width = fill
                  , view =
                        \index form ->
                            cell form model.currentIndex index <|
                                column [ width fill ]
                                    [ row [ width fill, padding 16 ]
                                        [ column
                                            [ width fill
                                            , spacing 8
                                            , Border.rounded 3
                                            ]
                                            [ el [ Font.size 20, Font.medium ] <| text form.title
                                            , paragraph [ Font.size 16 ]
                                                [ text form.message ]
                                            , newTabLink
                                                [ Font.color Color.cr_blue500
                                                , Font.medium
                                                , mouseOver [ Font.color Color.cr_blue550 ]
                                                ]
                                                { url = Form.link form model.origin
                                                , label = text <| Form.link form model.origin
                                                }
                                            ]
                                        ]
                                    , divider
                                    ]
                  }
                , { header = none
                  , width = shrink
                  , view =
                        \index form ->
                            cell form model.currentIndex index <|
                                column [ width fill, height fill ]
                                    [ column [ height fill, padding 16 ]
                                        [ link (centerY :: Font.color Color.cr_blue500 :: Font.medium :: UI.textButtonAttributes)
                                            { route = Route.Home <| Home.Route.FormEdit form.id
                                            , label = text "Réponses"
                                            }
                                        ]
                                    , divider
                                    ]
                  }
                ]
            }
        ]


divider : Element msg
divider =
    el [ width fill, height <| px 1, Background.color Color.gray300 ] none


cell : Form -> Int -> Int -> Element Msg -> Element Msg
cell form currentIndex index content =
    Route.link
        [ pointer
        , onMouseEnter <| DidEnterRow index
        , onMouseLeave DidLeaveRow
        , Background.color
            (if currentIndex == index then
                Color.gray100

             else
                Color.white
            )
        , height fill
        ]
        { route = Route.Home <| Home.Route.FormEdit form.id
        , label = el [ centerY, width fill, height fill ] content
        }


modal : Page -> Maybe (Element Msg)
modal page =
    case page of
        List ->
            Nothing

        Create m ->
            Create.view GotCreateMsg ClickedCloseCreate m |> Just
