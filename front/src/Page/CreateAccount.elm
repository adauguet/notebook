module Page.CreateAccount exposing
    ( Model
    , Msg
    , init
    , subscriptions
    , update
    , view
    )

import AccountData
import Api
import Browser.Events exposing (onAnimationFrameDelta)
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
        , centerX
        , centerY
        , clipX
        , column
        , el
        , fill
        , height
        , minimum
        , none
        , padding
        , paragraph
        , px
        , rotate
        , row
        , scrollbarY
        , shrink
        , spaceEvenly
        , spacing
        , spacingXY
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input exposing (defaultCheckbox)
import Email exposing (Email(..))
import Host exposing (Host)
import Http
import Route
import Tokens
    exposing
        ( CreateAccountErrorDescriptionTokens
        , CreateAccountTokens
        )
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , firstName : String
    , lastName : String
    , email : String
    , password : String
    , confirmPassword : String
    , state : State
    , showPassword : Bool
    }


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , firstName = ""
    , lastName = ""
    , email = ""
    , password = ""
    , confirmPassword = ""
    , state = Form Initial
    , showPassword = False
    }


type State
    = Form FormState
    | Loading Float
    | Success Email


type FormState
    = Initial
    | Error Error


type Error
    = UserAlreadyExists
    | BadRequest
    | Other Http.Error
    | AccountDataIdInvalid (List AccountData.Error)


errorDescription : CreateAccountErrorDescriptionTokens -> Error -> String
errorDescription tokens error =
    case error of
        UserAlreadyExists ->
            tokens.userAlreadyExists

        BadRequest ->
            tokens.badRequest

        Other httpError ->
            tokens.other httpError

        AccountDataIdInvalid list ->
            list
                |> List.map (AccountData.errorDescription tokens.accountDataErrorTokens)
                |> String.join "\n"


type Msg
    = DidInputFirstName String
    | DidInputLastName String
    | OnInputEmail String
    | OnInputPassword String
    | OnInputConfirmPassword String
    | OnClickCreateAccount
    | DidCreateAccount Email (Result Error ())
    | GotAngle Float
    | CheckedShowPassword Bool


makeError : Http.Error -> Error
makeError error =
    case error of
        Http.BadStatus 403 ->
            UserAlreadyExists

        Http.BadStatus 400 ->
            BadRequest

        _ ->
            Other error


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputFirstName firstName ->
            ( { model | firstName = firstName }, Cmd.none )

        DidInputLastName lastName ->
            ( { model | lastName = lastName }, Cmd.none )

        OnInputEmail email ->
            ( { model | email = email }, Cmd.none )

        OnInputPassword password ->
            ( { model | password = password }, Cmd.none )

        OnInputConfirmPassword confirmPassword ->
            ( { model | confirmPassword = confirmPassword }, Cmd.none )

        OnClickCreateAccount ->
            case AccountData.make model.firstName model.lastName model.email model.password model.confirmPassword of
                Ok data ->
                    ( { model | state = Loading 0 }
                    , Api.createAccount model.host data (Result.mapError makeError >> DidCreateAccount data.email)
                    )

                Err errors ->
                    ( { model | state = Form <| Error <| AccountDataIdInvalid errors }
                    , Cmd.none
                    )

        DidCreateAccount email (Ok _) ->
            ( { model | state = Success email }, Cmd.none )

        DidCreateAccount _ (Err error) ->
            ( { model | state = Form <| Error error }, Cmd.none )

        GotAngle angle ->
            case model.state of
                Loading step ->
                    ( { model | state = Loading <| angle + step }, Cmd.none )

                _ ->
                    ( model, Cmd.none )

        CheckedShowPassword isChecked ->
            ( { model | showPassword = isChecked }, Cmd.none )


view : Device -> CreateAccountTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView tokens model

        _ ->
            case model.state of
                Form formState ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column
                            [ centerX
                            , centerY
                            , spacing 30
                            , Border.rounded 5
                            , UI.shadowLg
                            , padding 50
                            , Background.color Color.white

                            -- , height shrink
                            , width <| px 500
                            , Font.letterSpacing 0
                            ]
                            [ column [ width fill, spacing 50 ]
                                [ UI.logo 22
                                , el [ Font.size 18 ] <| text tokens.createYourAccount
                                ]
                            , case formState of
                                Initial ->
                                    none

                                Error error ->
                                    el [ Font.color Color.red600 ] <| text <| errorDescription tokens.errorDescription error
                            , row [ spacing 10, width fill ]
                                [ Input.text []
                                    { onChange = DidInputFirstName
                                    , text = model.firstName
                                    , placeholder = Nothing
                                    , label = Input.labelAbove [] <| text tokens.firstName
                                    }
                                , Input.text []
                                    { onChange = DidInputLastName
                                    , text = model.lastName
                                    , placeholder = Nothing
                                    , label = Input.labelAbove [] <| text tokens.lastName
                                    }
                                ]
                            , Input.email []
                                { onChange = OnInputEmail
                                , text = model.email
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.email
                                }
                            , column [ width fill, spacing 15 ]
                                [ column [ width fill, spacing 5 ]
                                    [ row [ spacing 10, width fill ]
                                        [ Input.newPassword [ width fill ]
                                            { onChange = OnInputPassword
                                            , text = model.password
                                            , placeholder = Nothing
                                            , label = Input.labelAbove [] <| text tokens.password
                                            , show = model.showPassword
                                            }
                                        , Input.newPassword [ width fill ]
                                            { onChange = OnInputConfirmPassword
                                            , text = model.confirmPassword
                                            , placeholder = Nothing
                                            , label = Input.labelAbove [] <| text tokens.confirmYourPassword
                                            , show = model.showPassword
                                            }
                                        ]
                                    , paragraph
                                        [ Font.size 12, Font.color Color.gray500 ]
                                        [ text "Ce mot de passe protège vos données personnelles. Utilisez au moins 8 caractères, 12 de préférence." ]
                                    ]
                                , Input.checkbox []
                                    { onChange = CheckedShowPassword
                                    , icon = defaultCheckbox
                                    , checked = model.showPassword
                                    , label = Input.labelRight [] <| text "Afficher le mot de passe"
                                    }
                                ]
                            , row [ width fill, spacing 10 ]
                                [ Route.link []
                                    { route = Route.Login, label = text tokens.logInInstead }
                                , el [ alignRight ] <|
                                    Input.button
                                        UI.buttonAttributes
                                        { onPress = Just OnClickCreateAccount
                                        , label = text tokens.createAccount
                                        }
                                ]
                            ]

                Loading angle ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column UI.modalAttributes
                            [ UI.faIcon [ rotate angle, centerX, Font.size 24, Font.color UI.blue ] "fas fa-spinner"
                            , el [ centerX ] <| text tokens.creatingYourAccount
                            ]

                Success email ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column
                            [ centerX
                            , centerY
                            , spacing 30
                            , Border.rounded 5
                            , UI.shadowLg
                            , padding 50
                            , Background.color Color.white
                            , width (px 500)
                            ]
                            [ UI.faIcon
                                [ centerX
                                , Font.color Color.green600
                                , Font.size 36
                                ]
                                "fas fa-check-circle"
                            , paragraph [ Font.center ] [ text "Votre compte a été créé avec succès !" ]
                            , column [ spacing 15 ]
                                [ paragraph []
                                    [ text "Nous avons envoyé un email de confirmation à l'adresse "
                                    , el [ Font.bold ] <| text <| Email.raw email
                                    , text "."
                                    ]
                                , paragraph [] [ text "Merci de cliquer sur le lien contenu dans le mail pour afin de confirmer votre adresse email." ]
                                , paragraph [] [ text "À tout de suite ! 😉" ]
                                ]
                            ]


phoneView : CreateAccountTokens -> Model -> Element Msg
phoneView tokens model =
    case model.state of
        Form formState ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column
                    [ centerX
                    , centerY
                    , spacing 20
                    , width fill
                    , padding 20
                    , scrollbarY
                    ]
                    [ column [ width fill, spacing 50 ]
                        [ UI.logo 22
                        , paragraph [ Font.size 18 ] [ text tokens.createYourAccount ]
                        ]
                    , case formState of
                        Initial ->
                            none

                        Error error ->
                            el [ Font.color Color.red600 ] <| text <| errorDescription tokens.errorDescription error
                    , wrappedRow [ spacingXY 10 20, width fill ]
                        [ Input.text [ width <| minimum 200 <| fill ]
                            { onChange = DidInputFirstName
                            , text = model.firstName
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.firstName
                            }
                        , Input.text [ width <| minimum 200 <| fill ]
                            { onChange = DidInputLastName
                            , text = model.lastName
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.lastName
                            }
                        ]
                    , Input.email []
                        { onChange = OnInputEmail
                        , text = model.email
                        , placeholder = Nothing
                        , label = Input.labelAbove [] <| text tokens.email
                        }
                    , column [ width fill, spacing 10 ]
                        [ Input.newPassword [ width fill ]
                            { onChange = OnInputPassword
                            , text = model.password
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.password
                            , show = model.showPassword
                            }
                        , Input.newPassword [ width fill ]
                            { onChange = OnInputConfirmPassword
                            , text = model.confirmPassword
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.confirmYourPassword
                            , show = model.showPassword
                            }
                        , paragraph [ Font.size 12, Font.color Color.gray500 ] [ text "Ce mot de passe protège vos données personnelles. Utilisez au moins 8 caractères, 12 de préférence." ]
                        ]
                    , Input.checkbox []
                        { onChange = CheckedShowPassword
                        , icon = defaultCheckbox
                        , checked = model.showPassword
                        , label = Input.labelRight [] <| text "Afficher le mot de passe"
                        }
                    , el [ alignRight ] <|
                        Input.button
                            UI.buttonAttributes
                            { onPress = Just OnClickCreateAccount
                            , label = text tokens.createAccount
                            }
                    ]

        Loading angle ->
            column [ centerX, centerY, spacing 30, width fill, padding 20 ]
                [ UI.faIcon [ rotate angle, centerX, Font.size 24, Font.color UI.blue ] "fas fa-spinner"
                , paragraph [ Font.center ] [ text tokens.creatingYourAccount ]
                ]

        Success email ->
            column
                [ centerX
                , centerY
                , spacing 30
                , Background.color Color.white
                , width fill
                , padding 20
                ]
                [ UI.faIcon
                    [ centerX
                    , Font.color Color.green600
                    , Font.size 36
                    ]
                    "fas fa-check-circle"
                , paragraph [ Font.center ] [ text "Votre compte a été créé avec succès !" ]
                , column [ spacing 30 ]
                    [ paragraph []
                        [ text "Nous avons envoyé un email de confirmation à l'adresse "
                        , el [ Font.bold ] <| text <| Email.raw email
                        , text "."
                        ]
                    , paragraph [] [ text "Merci de cliquer sur le lien contenu dans le mail pour afin de confirmer votre adresse email." ]
                    , paragraph [] [ text "À tout de suite ! 😉" ]
                    ]
                ]


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.state of
        Loading _ ->
            onAnimationFrameDelta (\f -> f / 4 |> degrees) |> Sub.map GotAngle

        _ ->
            Sub.none
