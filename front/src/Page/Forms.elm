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
        , mouseOver
        , newTabLink
        , none
        , padding
        , shrink
        , spacing
        , table
        , text
        , width
        )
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


view : FormsTokens -> Model -> Element Msg
view _ model =
    column [ spacing 16, width fill ]
        [ el [ alignRight, padding 16 ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedCreate
                , label = text "Créer un formulaire"
                }
        , table []
            { data = model.forms
            , columns =
                [ { header = el [ padding 16 ] <| text "Titre"
                  , width = fill
                  , view =
                        \form ->
                            column [ width fill, height fill ]
                                [ column
                                    [ width fill
                                    , padding 16
                                    , centerY
                                    ]
                                    [ el [ Font.size 20, Font.medium ] <| text form.title

                                    -- , paragraph [ Font.size 16 ]
                                    --     [ text form.message ]
                                    -- , newTabLink
                                    --     [ Font.color Color.cr_blue500
                                    --     , Font.medium
                                    --     , mouseOver [ Font.color Color.cr_blue550 ]
                                    --     ]
                                    --     { url = Form.link form model.origin
                                    --     , label = text <| Form.link form model.origin
                                    --     }
                                    ]
                                ]
                  }
                , { header = el [ padding 16 ] <| text "Lien"
                  , width = shrink
                  , view =
                        \form ->
                            el [ width fill, padding 16, centerY ] <|
                                newTabLink [ Font.color Color.cr_blue500, Font.medium, mouseOver [ Font.color Color.cr_blue550 ] ]
                                    { url = Form.link form model.origin
                                    , label = text <| Form.link form model.origin
                                    }
                  }
                , { header = el [ padding 16 ] <| text "Réponses"
                  , width = shrink
                  , view =
                        \form ->
                            el [ width fill, padding 16, centerY, Font.alignRight ] <|
                                text <|
                                    String.fromInt form.count
                  }
                , { header = none
                  , width = shrink
                  , view =
                        \form ->
                            el [ width fill, padding 16, centerY ] <|
                                link (centerY :: Font.color Color.cr_blue500 :: Font.medium :: UI.textButtonAttributes)
                                    { route = Route.Home <| Home.Route.FormEdit form.id
                                    , label = text "Afficher"
                                    }
                  }
                ]
            }
        ]


modal : Page -> Maybe (Element Msg)
modal page =
    case page of
        List ->
            Nothing

        Create m ->
            Create.view GotCreateMsg ClickedCloseCreate m |> Just
