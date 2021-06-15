module Page.Form exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Element
    exposing
        ( Element
        , alignBottom
        , alignRight
        , centerX
        , centerY
        , clip
        , column
        , el
        , fill
        , focused
        , height
        , html
        , inFront
        , maximum
        , mouseOver
        , none
        , padding
        , paddingEach
        , paddingXY
        , paragraph
        , px
        , row
        , spacing
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Form exposing (Form)
import FormAnswer exposing (FormAnswer)
import Home.Route
import Host exposing (Host)
import Http
import Route
import Svg
import Svg.Attributes as Attributes
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UUID exposing (UUID)


type Model
    = Loading Host
    | Form FormModel
    | Success String


type alias FormModel =
    { host : Host
    , form : Form
    , state : FormState
    , name : String
    , street : String
    , streetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    }


initialForm : Host -> Form -> FormModel
initialForm host form =
    { host = host
    , form = form
    , state = Initial
    , name = ""
    , street = ""
    , streetLine2 = ""
    , postalCode = ""
    , city = ""
    , country = ""
    }


type FormState
    = Initial
    | Uploading
    | Error Error


type Error
    = NameIsEmpty
    | AddressIsEmpty
    | Network


init : Host -> UUID -> ( Model, Cmd Msg )
init host uuid =
    ( Loading host
    , Api.getForm host uuid GotForm
    )


type Msg
    = GotForm (Result Http.Error Form)
    | FormMsg FormMsg
    | DidSend (Result Http.Error ())


type FormMsg
    = OnInputName String
    | OnInputStreet String
    | OnInputStreetLine2 String
    | OnInputPostalCode String
    | OnInputCity String
    | OnInputCountry String
    | OnClickSend


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case ( msg, model ) of
        ( GotForm (Ok form), Loading host ) ->
            ( Form <| initialForm host form, Cmd.none )

        ( FormMsg subMsg, Form m ) ->
            Tuple.mapFirst Form <| updateForm subMsg m

        ( DidSend (Err _), Form m ) ->
            ( Form { m | state = Error Network }, Cmd.none )

        ( DidSend (Ok _), Form m ) ->
            ( Success m.form.owner.givenName, Cmd.none )

        ( _, Success _ ) ->
            ( model, Cmd.none )

        ( _, _ ) ->
            ( model, Cmd.none )


updateForm : FormMsg -> FormModel -> ( FormModel, Cmd Msg )
updateForm msg model =
    case msg of
        OnInputName name ->
            ( { model | name = name }, Cmd.none )

        OnInputStreet street ->
            ( { model | street = street }, Cmd.none )

        OnInputStreetLine2 streetLine2 ->
            ( { model | streetLine2 = streetLine2 }, Cmd.none )

        OnInputPostalCode postalCode ->
            ( { model | postalCode = String.filter Char.isDigit postalCode }, Cmd.none )

        OnInputCity city ->
            ( { model | city = city }, Cmd.none )

        OnInputCountry country ->
            ( { model | country = country }, Cmd.none )

        OnClickSend ->
            if String.isEmpty model.name then
                ( { model | state = Error NameIsEmpty }, Cmd.none )

            else
                let
                    address =
                        Address model.street model.streetLine2 model.postalCode model.city model.country
                in
                if address == Address.empty then
                    ( { model | state = Error AddressIsEmpty }, Cmd.none )

                else
                    let
                        answer =
                            FormAnswer model.name address
                    in
                    ( { model | state = Uploading }, Api.postFormAnswer model.host model.form.uuid answer DidSend )


view : Model -> Element Msg
view model =
    case model of
        Loading _ ->
            none

        Form m ->
            formView m |> Element.map FormMsg

        Success name ->
            successView name


formView : FormModel -> Element FormMsg
formView model =
    column
        [ centerX
        , centerY
        , spacing 36
        , width <| maximum 800 <| fill
        , padding 16
        ]
        [ UI.logo 24
        , paragraph [ Font.size 24, Font.medium ] [ text model.form.title ]
        , paragraph [ Font.size 18, Font.medium ] [ text model.form.message ]
        , mail <| contentView model
        , case model.state of
            Error error ->
                el [ Font.color Color.red500, Font.medium ] <|
                    text
                        (case error of
                            Network ->
                                ""

                            NameIsEmpty ->
                                "Le nom n'est pas renseigné."

                            AddressIsEmpty ->
                                "L'adresse n'est pas renseignée."
                        )

            _ ->
                none
        , Input.button
            [ alignRight
            , Font.semiBold
            , Background.color Color.white
            , Border.rounded 5
            , Border.shadow
                { offset = ( 0, 1 )
                , size = 2
                , blur = 4
                , color = Color.gray200
                }
            , paddingXY 32 16
            , mouseOver
                [ Background.color Color.gray100 ]
            ]
            { onPress = Just OnClickSend
            , label =
                case model.state of
                    Uploading ->
                        text "..."

                    _ ->
                        text "Envoyer mon adresse"
            }
        ]


contentView : FormModel -> Element FormMsg
contentView model =
    let
        inputAttributes =
            [ Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
            , Border.rounded 0
            , paddingEach { top = 16, left = 0, right = 0, bottom = 8 }
            , focused [ Border.color Color.black ]
            ]
    in
    el [ width fill, height fill ] <|
        column [ padding 36, alignBottom, alignRight ]
            [ Input.text inputAttributes
                { onChange = OnInputName
                , text = model.name
                , placeholder = Just <| Input.placeholder [] <| text "Nom"
                , label = Input.labelHidden "Nom"
                }
            , Input.text inputAttributes
                { onChange = OnInputStreet
                , text = model.street
                , placeholder = Just <| Input.placeholder [] <| text "Adresse"
                , label = Input.labelHidden "Adresse"
                }
            , Input.text inputAttributes
                { onChange = OnInputStreetLine2
                , text = model.streetLine2
                , placeholder = Just <| Input.placeholder [] <| text "Adresse ligne 2"
                , label = Input.labelHidden "Adresse ligne 2"
                }
            , row [ width fill, spacing 8 ]
                [ Input.text (inputAttributes ++ [ width <| px 120 ])
                    { onChange = OnInputPostalCode
                    , text = model.postalCode
                    , placeholder = Just <| Input.placeholder [] <| text "Code postal"
                    , label = Input.labelHidden "Code postal"
                    }
                , Input.text inputAttributes
                    { onChange = OnInputCity
                    , text = model.city
                    , placeholder = Just <| Input.placeholder [] <| text "Ville"
                    , label = Input.labelHidden "Ville"
                    }
                ]
            , Input.text inputAttributes
                { onChange = OnInputCountry
                , text = model.country
                , placeholder = Just <| Input.placeholder [] <| text "Pays"
                , label = Input.labelHidden "Pays"
                }
            ]


mail : Element msg -> Element msg
mail content =
    el
        [ width fill
        , height <| px 400
        , Border.rounded 5
        , clip
        , Border.shadow
            { offset = ( 0, 0 )
            , size = 4
            , blur = 8
            , color = Color.gray200
            }
        , inFront <|
            el
                [ centerX
                , centerY
                , width fill
                , height fill
                , padding 16
                ]
            <|
                el
                    [ centerX
                    , centerY
                    , width fill
                    , height fill
                    , Background.color Color.white
                    ]
                    content
        ]
        (stripes 20)


stripes : Int -> Element msg
stripes width =
    html <|
        Svg.svg
            [ Attributes.width "100%"
            , Attributes.height "100%"
            ]
            [ Svg.defs []
                [ Svg.pattern
                    [ Attributes.id "pattern_BBqHj"
                    , Attributes.patternUnits "userSpaceOnUse"
                    , Attributes.width <| String.fromInt <| width * 4
                    , Attributes.height <| String.fromInt <| width * 4
                    , Attributes.patternTransform "rotate(45)"
                    ]
                    [ Svg.line
                        [ Attributes.x1 <| String.fromInt <| width // 2
                        , Attributes.y1 "0"
                        , Attributes.x2 <| String.fromInt <| width // 2
                        , Attributes.y2 <| String.fromInt <| width * 4
                        , Attributes.stroke "#292d86"
                        , Attributes.strokeWidth <| String.fromInt <| width
                        ]
                        []
                    , Svg.line
                        [ Attributes.x1 <| String.fromInt <| width // 2 + width * 2
                        , Attributes.y1 "0"
                        , Attributes.x2 <| String.fromInt <| width // 2 + width * 2
                        , Attributes.y2 <| String.fromInt <| width * 4
                        , Attributes.stroke "#ea1c25"
                        , Attributes.strokeWidth <| String.fromInt <| width
                        ]
                        []
                    ]
                ]
            , Svg.rect
                [ Attributes.width "100%"
                , Attributes.height "100%"
                , Attributes.fill "url(#pattern_BBqHj)"
                , Attributes.opacity "1"
                ]
                []
            ]


successView : String -> Element msg
successView name =
    column [ centerX, centerY, spacing 36, padding 16 ]
        [ UI.logo 24
        , column
            [ centerX
            , spacing 24
            , Border.shadow { blur = 16, color = Color.gray200, offset = ( 0, 2 ), size = 4 }
            , Border.rounded 5
            , padding 24
            , width fill
            ]
            [ UI.faIcon
                [ centerX
                , Font.color Color.green600
                , Font.size 36
                ]
                "fas fa-check-circle"
            , paragraph
                [ centerX, Font.size 24, Font.center ]
                [ text "Votre adresse a été envoyée avec succès !" ]
            , paragraph
                [ centerX, Font.size 18, Font.center ]
                [ text <| "Elle arrivera directement dans les contacts de " ++ name ++ ". 😎" ]
            ]
        , column [ spacing 16, Font.size 18 ]
            [ paragraph []
                [ text "Vous avez besoin de "
                , el [ Font.semiBold ] <| text "récupérer les adresses"
                , text " de vos contacts ?"
                ]
            , paragraph []
                [ text "Vous voulez vous "
                , el [ Font.semiBold ] <| text "simplifier la vie"
                , text " dans la gestion de vos contacts ?"
                ]
            , paragraph []
                [ text "Créez votre compte sur "
                , UI.logo 18
                , text ", le gestionnaire de contacts de "
                , el [ Font.semiBold ] <| text "nouvelle génération"
                , text " !"
                ]
            , paragraph [] [ text "C'est gratuit, rapide, et privé !" ]
            ]
        , wrappedRow [ width fill, spacing 8, Font.size 18 ]
            [ Route.link UI.containedButtonAttributes
                { route = Route.Home Home.Route.Contacts
                , label = text "En savoir plus"
                }
            , Route.link (alignRight :: UI.buttonAttributes)
                { route = Route.CreateAccount
                , label = text "Créer mon compte"
                }
            ]
        , paragraph [ Font.color Color.gray500 ]
            [ text "NB: Et on ne fait "
            , el [ Font.semiBold ] <| text "aucun usage"
            , text " de vos données personnelles. 😉"
            ]
        ]
