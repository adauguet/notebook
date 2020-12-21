module Page.CreateAccount exposing
    ( Model
    , Msg
    , init
    , update
    , view
    )

import AccountData
import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
        , alignTop
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , minimum
        , none
        , padding
        , paragraph
        , row
        , scrollbarY
        , shrink
        , spacing
        , spacingXY
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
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
    , shouldUseEmail : Bool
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
    , shouldUseEmail = True
    }


type State
    = Form FormState
    | Loading
    | Success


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
    | DidCreateAccount (Result Error ())
    | DidCheckUseEmail Bool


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
            case AccountData.make model.firstName model.lastName model.email model.password model.confirmPassword model.shouldUseEmail of
                Ok data ->
                    ( { model | state = Loading }
                    , Api.createAccount model.host data (Result.mapError makeError >> DidCreateAccount)
                    )

                Err errors ->
                    ( { model | state = Form <| Error <| AccountDataIdInvalid errors }
                    , Cmd.none
                    )

        DidCreateAccount (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidCreateAccount (Err error) ->
            ( { model | state = Form <| Error error }, Cmd.none )

        DidCheckUseEmail bool ->
            ( { model | shouldUseEmail = bool }, Cmd.none )


view : Device -> CreateAccountTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView tokens model

        _ ->
            case model.state of
                Form formState ->
                    column
                        [ centerX
                        , centerY
                        , spacing 30
                        , Border.rounded 5
                        , UI.shadowLg
                        , padding 50
                        , Background.color Color.white
                        , height shrink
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
                        , column [ width fill, spacing 10 ]
                            [ Input.email []
                                { onChange = OnInputEmail
                                , text = model.email
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.email
                                }
                            , Input.checkbox []
                                { onChange = DidCheckUseEmail
                                , icon = Input.defaultCheckbox
                                , checked = model.shouldUseEmail
                                , label = Input.labelRight [] (text "Ajouter cet email dans mes coordonnées.")
                                }
                            ]
                        , column [ width fill, spacing 10 ]
                            [ Input.newPassword [ width fill ]
                                { onChange = OnInputPassword
                                , text = model.password
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.password
                                , show = False
                                }
                            , Input.newPassword [ width fill ]
                                { onChange = OnInputConfirmPassword
                                , text = model.confirmPassword
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.confirmYourPassword
                                , show = False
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

                Loading ->
                    column UI.modalAttributes
                        [ text tokens.creatingYourAccount ]

                Success ->
                    column UI.modalAttributes
                        [ paragraph [] [ text tokens.weSentYouAConfirmationEmail ]
                        , paragraph [] [ text tokens.pleaseCheckYourInboxAndConfirmYourEmail ]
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
                        , el [ Font.size 18 ] <| text tokens.createYourAccount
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
                    , column [ width fill, spacing 10 ]
                        [ Input.email []
                            { onChange = OnInputEmail
                            , text = model.email
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.email
                            }
                        , Input.checkbox [ alignTop ]
                            { onChange = DidCheckUseEmail
                            , icon = Input.defaultCheckbox
                            , checked = model.shouldUseEmail
                            , label = Input.labelRight [ width fill ] (paragraph [ width fill ] [ text "Ajouter cet email dans mes coordonnées." ])
                            }
                        ]
                    , column [ width fill, spacing 10 ]
                        [ Input.newPassword [ width fill ]
                            { onChange = OnInputPassword
                            , text = model.password
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.password
                            , show = False
                            }
                        , Input.newPassword [ width fill ]
                            { onChange = OnInputConfirmPassword
                            , text = model.confirmPassword
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.confirmYourPassword
                            , show = False
                            }
                        ]
                    , Input.button
                        UI.buttonAttributes
                        { onPress = Just OnClickCreateAccount
                        , label = text tokens.createAccount
                        }
                    ]

        Loading ->
            column UI.modalAttributes
                [ text tokens.creatingYourAccount ]

        Success ->
            column UI.modalAttributes
                [ paragraph [] [ text tokens.weSentYouAConfirmationEmail ]
                , paragraph [] [ text tokens.pleaseCheckYourInboxAndConfirmYourEmail ]
                ]
