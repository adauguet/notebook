module Page.Form.Edit exposing (Error(..), Model, Msg, init, update, view)

import Element
    exposing
        ( Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , none
        , padding
        , px
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Form exposing (Form)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { title : String
    , message : String
    , error : Maybe Error
    }


type Error
    = TitleIsEmpty
    | MessageIsEmpty
    | Network


init : Form -> Model
init form =
    { title = form.title
    , message = form.message
    , error = Nothing
    }


type Msg
    = OnChangeTitle String
    | OnChangeMessage String


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        OnChangeTitle title ->
            ( { model | title = title }, Cmd.none )

        OnChangeMessage message ->
            ( { model | message = message }, Cmd.none )


view : (Msg -> msg) -> msg -> msg -> Model -> Element msg
view parentMsg clickedClose clickedSave model =
    column
        [ spacing 16
        , centerX
        , centerY
        , Background.color Color.white
        , Border.rounded 5
        , padding 36
        , spacing 24
        , width <| px 400
        ]
        [ row [ width fill ]
            [ el [ Font.bold, Font.size 20 ] <| text "Modifier"
            , Input.button (alignRight :: UI.textButtonAttributes)
                { onPress = Just clickedClose
                , label = UI.faIcon [] "fas fa-times"
                }
            ]
        , Input.text []
            { onChange = parentMsg << OnChangeTitle
            , text = model.title
            , placeholder = Nothing
            , label =
                Input.labelAbove [ Font.size 18, Font.semiBold ] <|
                    row [ spacing 8 ]
                        [ text "Titre"
                        , UI.faIcon
                            [ Font.color Color.red600
                            , Font.size 10
                            ]
                            "fas fa-star-of-life"
                        ]
            }
        , Input.multiline []
            { onChange = parentMsg << OnChangeMessage
            , text = model.message
            , placeholder = Nothing
            , label =
                Input.labelAbove [ Font.size 18, Font.semiBold ] <|
                    row [ spacing 8 ]
                        [ text "Message"
                        , UI.faIcon
                            [ Font.color Color.red600
                            , Font.size 10
                            ]
                            "fas fa-star-of-life"
                        ]
            , spellcheck = False
            }
        , case model.error of
            Just error ->
                el [ Font.color Color.red600 ] <|
                    case error of
                        TitleIsEmpty ->
                            text "Le titre ne doit pas être vide."

                        MessageIsEmpty ->
                            text "Le message ne doit pas être vide."

                        Network ->
                            text "Oups. Il y a un bug ..."

            Nothing ->
                none
        , row [ width fill, spacing 8 ]
            [ Input.button (alignRight :: UI.buttonAttributes)
                { onPress = Just clickedSave
                , label = text "Enregistrer"
                }
            ]
        ]
