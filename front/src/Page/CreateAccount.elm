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
        ( Color
        , Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , none
        , padding
        , paragraph
        , rgb255
        , row
        , shrink
        , spacing
        , text
        , width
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


view : CreateAccountTokens -> Model -> Element Msg
view tokens model =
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
                    [ paragraph
                        [ Font.center
                        , Font.size 24
                        , Font.bold
                        , Font.family
                            [ Font.typeface "Montserrat"
                            , Font.sansSerif
                            ]
                        ]
                        [ el [ Font.color red ] <| text "Co"
                        , el [ Font.color blue ] <| text "Répertoire"
                        , el [ Font.color gray ] <| text ".com"
                        ]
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


red : Color
red =
    rgb255 235 76 99


blue : Color
blue =
    rgb255 85 191 209


gray : Color
gray =
    rgb255 67 67 78
