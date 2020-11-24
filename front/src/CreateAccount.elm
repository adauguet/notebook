module CreateAccount exposing (Model, Msg, init, update, view)

import AccountData
import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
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
import Tokens exposing (CreateAccountTokens)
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
    }


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    , firstName = "Antoine"
    , lastName = "DAUGUET"
    , email = "person19@example.com"
    , password = "abcdefghijklmnopqrstuvwxyz"
    , confirmPassword = "abcdefghijklmnopqrstuvwxyz"
    , state = Form Initial
    }


type State
    = Form FormState
    | Loading
    | Success


type FormState
    = Initial
    | Error CreateAccountError


type Msg
    = DidInputFirstName String
    | DidInputLastName String
    | OnInputEmail String
    | OnInputPassword String
    | OnInputConfirmPassword String
    | OnClickCreateAccount
    | DidCreateAccount (Result CreateAccountError ())


type CreateAccountError
    = UserAlreadyExists
    | BadRequest
    | Other Http.Error
    | PasswordsDoNotMatch
    | AuthIsInvalid String


errorDescription : CreateAccountError -> String
errorDescription error =
    case error of
        UserAlreadyExists ->
            "An error occurred: user already exists."

        BadRequest ->
            "An error occurred: bad request."

        Other _ ->
            "An unknown error occurred."

        PasswordsDoNotMatch ->
            "Passwords do not match."

        AuthIsInvalid msg ->
            msg


makeError : Http.Error -> CreateAccountError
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
            if model.password /= model.confirmPassword then
                ( { model | state = Form <| Error PasswordsDoNotMatch }, Cmd.none )

            else
                case AccountData.make model.firstName model.lastName model.email model.password of
                    Ok data ->
                        ( { model | state = Loading }
                        , Api.createAccount model.host data (Result.mapError makeError >> DidCreateAccount)
                        )

                    Err errors ->
                        ( { model | state = Form <| Error <| AuthIsInvalid <| String.join "\n" errors }
                        , Cmd.none
                        )

        DidCreateAccount (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidCreateAccount (Err error) ->
            ( { model | state = Form <| Error error }, Cmd.none )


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
                [ text tokens.createYourAccount
                , case formState of
                    Initial ->
                        none

                    Error error ->
                        el [ Font.color Color.red600 ] <| text <| errorDescription error
                , row [ spacing 10 ]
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
                , row [ width fill, spacing 10 ]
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
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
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
