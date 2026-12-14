module Page.Form exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Basics.String.Extra as String
import Element
    exposing
        ( Attribute
        , Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignBottom
        , alignRight
        , centerX
        , centerY
        , clip
        , column
        , el
        , fill
        , fillPortion
        , focused
        , height
        , html
        , inFront
        , maximum
        , mouseOver
        , moveDown
        , none
        , padding
        , paddingEach
        , paddingXY
        , paragraph
        , px
        , row
        , spacing
        , text
        , textColumn
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Form exposing (Form)
import FormAnswerData exposing (FormAnswerData)
import Home.Route
import Host exposing (Host)
import Http
import Route
import Situation exposing (Situation(..))
import Svg
import Svg.Attributes as Attributes
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UUID exposing (UUID)


type Model
    = Loading Host
    | NotFound
    | Form FormModel
    | Success String


type alias FormModel =
    { host : Host
    , form : Form
    , state : FormState
    , firstName1 : String
    , firstName2 : String
    , lastName : String
    , street : String
    , streetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    , option : RadioOption
    }


type RadioOption
    = RadioSingle
    | RadioCouple


initialForm : Host -> Form -> FormModel
initialForm host form =
    { host = host
    , form = form
    , state = Initial
    , firstName1 = ""
    , firstName2 = ""
    , lastName = ""
    , street = ""
    , streetLine2 = ""
    , postalCode = ""
    , city = ""
    , country = ""
    , option = RadioCouple
    }


type FormState
    = Initial
    | Uploading
    | Error Error


type Error
    = FirstNameIsEmpty
    | LastNameIsEmpty
    | AddressIsEmpty
    | Network


init : Host -> UUID -> ( Model, Cmd Msg )
init host uuid =
    ( Loading host
    , Api.getFormByUUID host uuid GotForm
    )


type Msg
    = GotForm (Result Http.Error Form)
    | FormMsg FormMsg
    | DidSend (Result Http.Error ())


type FormMsg
    = OnInputFirstName String
    | OnInputFirstName2 String
    | OnInputLastName String
    | OnInputStreet String
    | OnInputStreetLine2 String
    | OnInputPostalCode String
    | OnInputCity String
    | OnInputCountry String
    | OnClickSend
    | DidSelectOption RadioOption


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case ( msg, model ) of
        ( GotForm (Ok form), Loading host ) ->
            ( Form <| initialForm host form, Cmd.none )

        ( GotForm (Err _), Loading _ ) ->
            ( NotFound, Cmd.none )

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
        OnInputFirstName firstName ->
            ( { model | firstName1 = firstName }, Cmd.none )

        OnInputFirstName2 firstName2 ->
            ( { model | firstName2 = firstName2 }, Cmd.none )

        OnInputLastName lastName ->
            ( { model | lastName = lastName }, Cmd.none )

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
            case Situation.make model.firstName1 model.firstName2 of
                Err Situation.FirstNameIsEmpty ->
                    ( { model | state = Error FirstNameIsEmpty }, Cmd.none )

                Ok situation ->
                    if String.isEmpty model.lastName then
                        ( { model | state = Error LastNameIsEmpty }, Cmd.none )

                    else
                        let
                            address =
                                Address model.street model.streetLine2 model.postalCode model.city model.country
                        in
                        if Address.isEmpty address then
                            ( { model | state = Error AddressIsEmpty }, Cmd.none )

                        else
                            let
                                answer =
                                    FormAnswerData situation model.lastName address
                            in
                            ( { model | state = Uploading }, Api.postFormAnswers model.host model.form.uuid answer DidSend )

        DidSelectOption option ->
            ( { model | option = option }, Cmd.none )


view : Device -> Model -> Element Msg
view { class, orientation } model =
    case ( class, orientation, model ) of
        ( _, _, Loading _ ) ->
            none

        ( _, _, NotFound ) ->
            notFoundView

        ( Phone, Portrait, Form m ) ->
            formViewPhone m |> Element.map FormMsg

        ( _, _, Form m ) ->
            formView m |> Element.map FormMsg

        ( _, _, Success name ) ->
            successView name


notFoundView : Element msg
notFoundView =
    column
        [ centerX
        , centerY
        , spacing 32
        , width <| maximum 500 <| fill
        ]
        [ UI.logo 22
        , textColumn [ width fill ]
            [ paragraph [ Font.size 24, Font.bold ]
                [ text "Oups. Ce formulaire n'a pas été trouvé."
                ]
            ]
        , textColumn [ width fill, Font.size 18, spacing 16 ]
            [ paragraph [] [ text "De deux choses l'une :" ]
            , paragraph [] [ text "Soit le formulaire a été supprimé par son propriétaire. Désolé !" ]
            , paragraph [] [ text "Soit vous êtes un petit malin qui fait joujou avec l'identifiant ..." ]
            ]
        ]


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
        , options model.option
        , mail <| contentView model
        , errorMsg model.state
        , sendButton model.state
        ]


formViewPhone : FormModel -> Element FormMsg
formViewPhone model =
    let
        border =
            el [ width fill, height <| px 12, Border.rounded 5, clip ] <| stripes 20
    in
    column
        [ spacing 36
        , width <| maximum 800 <| fill
        , padding 16
        ]
        [ UI.logo 24
        , paragraph [ Font.size 24, Font.medium ] [ text model.form.title ]
        , paragraph [ Font.size 18, Font.medium ] [ text model.form.message ]
        , options model.option
        , column [ spacing 0 ]
            [ border
            , column [ width fill ]
                [ case model.option of
                    RadioSingle ->
                        firstName1Input model.firstName1

                    RadioCouple ->
                        row [ spacing 8 ]
                            [ firstName1Input model.firstName1
                            , el [ centerY, moveDown 3 ] <| text "et"
                            , firstName2Input model.firstName2
                            ]
                , lastNameInput model.lastName
                ]
            ]
        , column [ spacing 16 ]
            [ column [ width fill ]
                [ streetInput model.street
                , streetLine2Input model.streetLine2
                , row [ spacing 8 ]
                    [ el [ width <| fillPortion 1 ] <| postalCodeInput model.postalCode
                    , el [ width <| fillPortion 2 ] <| cityInput model.city
                    ]
                , countryInput model.country
                ]
            , border
            ]
        , errorMsg model.state
        , sendButton model.state
        ]


inputAttributes : List (Attribute msg)
inputAttributes =
    [ Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
    , Border.rounded 0
    , paddingEach { top = 16, left = 0, right = 0, bottom = 8 }
    , focused [ Border.color Color.black ]
    ]


firstName1Input : String -> Element FormMsg
firstName1Input firstName1 =
    Input.text inputAttributes
        { onChange = OnInputFirstName
        , text = firstName1
        , placeholder = Just <| Input.placeholder [] <| text "Prénom"
        , label = Input.labelHidden "Prénom"
        }


firstName2Input : String -> Element FormMsg
firstName2Input firstName2 =
    Input.text inputAttributes
        { onChange = OnInputFirstName2
        , text = firstName2
        , placeholder = Just <| Input.placeholder [] <| text "Prénom"
        , label = Input.labelHidden "Prénom"
        }


lastNameInput : String -> Element FormMsg
lastNameInput lastName =
    Input.text inputAttributes
        { onChange = OnInputLastName
        , text = lastName
        , placeholder = Just <| Input.placeholder [] <| text "Nom"
        , label = Input.labelHidden "Nom"
        }


streetInput : String -> Element FormMsg
streetInput street =
    Input.text inputAttributes
        { onChange = OnInputStreet
        , text = street
        , placeholder = Just <| Input.placeholder [] <| text "Adresse"
        , label = Input.labelHidden "Adresse"
        }


streetLine2Input : String -> Element FormMsg
streetLine2Input streetLine2 =
    Input.text inputAttributes
        { onChange = OnInputStreetLine2
        , text = streetLine2
        , placeholder = Nothing
        , label = Input.labelHidden "Adresse ligne 2"
        }


postalCodeInput : String -> Element FormMsg
postalCodeInput postalCode =
    Input.text inputAttributes
        { onChange = OnInputPostalCode
        , text = postalCode
        , placeholder = Just <| Input.placeholder [] <| text "Code postal"
        , label = Input.labelHidden "Code postal"
        }


cityInput : String -> Element FormMsg
cityInput city =
    Input.text inputAttributes
        { onChange = OnInputCity
        , text = city
        , placeholder = Just <| Input.placeholder [] <| text "Ville"
        , label = Input.labelHidden "Ville"
        }


countryInput : String -> Element FormMsg
countryInput country =
    Input.text inputAttributes
        { onChange = OnInputCountry
        , text = country
        , placeholder = Just <| Input.placeholder [] <| text "Pays"
        , label = Input.labelHidden "Pays"
        }


contentView : FormModel -> Element FormMsg
contentView model =
    el [ width fill, height fill ] <|
        column [ padding 36, alignBottom, alignRight, spacing 4, width <| px 500 ]
            [ case model.option of
                RadioSingle ->
                    row [ spacing 8 ]
                        [ firstName1Input model.firstName1
                        , lastNameInput model.lastName
                        ]

                RadioCouple ->
                    row [ width fill, spacing 8 ]
                        [ firstName1Input model.firstName1
                        , el [ centerY, moveDown 3 ] <| text "et"
                        , firstName2Input model.firstName2
                        , lastNameInput model.lastName
                        ]
            , streetInput model.street
            , streetLine2Input model.streetLine2
            , row [ width fill, spacing 8 ]
                [ el [ width <| fillPortion 1 ] <| postalCodeInput model.postalCode
                , el [ width <| fillPortion 2 ] <| cityInput model.city
                ]
            , countryInput model.country
            ]


mail : Element msg -> Element msg
mail content =
    el
        [ width fill
        , height <| px 400
        , Border.rounded 5
        , clip
        , Border.glow Color.gray200 8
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
            , paragraph [] [ text "C'est gratuit, privé, et sécurisé !" ]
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


options : RadioOption -> Element FormMsg
options option =
    el [ alignRight ] <|
        Input.radioRow [ spacing 16 ]
            { onChange = DidSelectOption
            , options =
                [ Input.option RadioSingle <| text "👤 Célib'"
                , Input.option RadioCouple <| text "👥 Couple"
                ]
            , selected = Just option
            , label = Input.labelHidden ""
            }


errorMsg : FormState -> Element FormMsg
errorMsg state =
    case state of
        Error error ->
            el [ Font.color Color.red600, Font.medium ] <|
                text
                    (case error of
                        Network ->
                            ""

                        FirstNameIsEmpty ->
                            "Le prénom n'est pas renseigné"

                        LastNameIsEmpty ->
                            "Le nom n'est pas renseigné."

                        AddressIsEmpty ->
                            "L'adresse n'est pas renseignée."
                    )

        _ ->
            none


sendButton : FormState -> Element FormMsg
sendButton state =
    Input.button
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
            case state of
                Uploading ->
                    text "..."

                _ ->
                    text "Envoyer mon adresse"
        }
