module Page.Form.Create exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , row
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import FormData exposing (FormData)
import Host exposing (Host)
import Http
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , title : String
    , message : String
    , error : Maybe Error
    }


type Error
    = TitleIsEmpty
    | MessageIsEmpty


init : Host -> Model
init host =
    { host = host
    , title = ""
    , message = ""
    , error = Nothing
    }


type Msg
    = OnInputTitle String
    | OnInputMessage String
    | ClickedCreate


update : (Result Http.Error () -> msg) -> Msg -> Model -> ( Model, Cmd msg )
update parentMsg msg model =
    case msg of
        OnInputTitle title ->
            ( { model | title = title }, Cmd.none )

        OnInputMessage message ->
            ( { model | message = message }, Cmd.none )

        ClickedCreate ->
            if String.isEmpty model.title then
                ( { model | error = Just TitleIsEmpty }, Cmd.none )

            else if String.isEmpty model.message then
                ( { model | error = Just MessageIsEmpty }, Cmd.none )

            else
                ( model, Api.createForm model.host (FormData model.title model.message) parentMsg )


view : (Msg -> msg) -> msg -> Model -> Element msg
view parentMsg clickedCancel model =
    column UI.modalAttributes
        [ row [ width fill ]
            [ el [ Font.bold, Font.size 20 ] <| text "Nouveau formulaire"
            , Input.button (alignRight :: UI.textButtonAttributes)
                { onPress = Just clickedCancel
                , label = UI.faIcon [] "fas fa-times"
                }
            ]
        , Input.text []
            { onChange = OnInputTitle >> parentMsg
            , text = model.title
            , placeholder = Nothing
            , label =
                Input.labelAbove [ Font.size 18, Font.semiBold ] <|
                    row [ spacing 4 ]
                        [ text "Titre"
                        , UI.faIcon
                            [ Font.color Color.red600
                            , Font.size 10
                            ]
                            "fas fa-star-of-life"
                        ]
            }
        , Input.multiline []
            { onChange = OnInputMessage >> parentMsg
            , text = model.message
            , placeholder = Nothing
            , label =
                Input.labelAbove [ Font.size 18, Font.semiBold ] <|
                    row [ spacing 4 ]
                        [ text "Message"
                        , UI.faIcon
                            [ Font.color Color.red600
                            , Font.size 10
                            ]
                            "fas fa-star-of-life"
                        ]
            , spellcheck = True
            }
        , Input.button (alignRight :: UI.buttonAttributes)
            { onPress = Just (parentMsg ClickedCreate)
            , label = text "Créer un formulaire"
            }
        ]
