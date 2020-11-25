module ResetPassword exposing (Model, Msg, init, subscriptions, update, view)

import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , none
        , paragraph
        , text
        )
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import Host exposing (Host)
import Http exposing (Error)
import Password exposing (Password)
import ResetToken exposing (ResetToken)
import Route
import Tokens exposing (ResetPasswordTokens)
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , email : Email
    , token : ResetToken
    , password : String
    , confirmPassword : String
    , state : State
    }


type State
    = Form FormState
    | Success


type FormState
    = Default
    | Error String
    | PasswordError Password.Error


init : Key -> Host -> Email -> ResetToken -> Model
init key host email token =
    { key = key
    , host = host
    , email = email
    , token = token
    , password = ""
    , confirmPassword = ""
    , state = Form Default
    }


type Msg
    = DidInputPassword String
    | DidInputConfirmPassword String
    | ClickedReset
    | DidResetPassword (Result Error ())
    | ClickedLogIn
    | GotPassword Password


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputPassword password ->
            ( { model | password = password }, Cmd.none )

        DidInputConfirmPassword confirmPassword ->
            ( { model | confirmPassword = confirmPassword }, Cmd.none )

        ClickedReset ->
            if model.password /= model.confirmPassword then
                ( { model | state = Form <| PasswordError Password.PasswordsDoNotMatch }, Cmd.none )

            else
                case Password.make (Email.raw model.email) model.password of
                    Ok cmd ->
                        ( model, cmd )

                    Err error ->
                        ( { model | state = Form <| PasswordError error }, Cmd.none )

        GotPassword password ->
            ( model, Api.resetPassword model.host model.email password model.token DidResetPassword )

        DidResetPassword (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidResetPassword (Err _) ->
            ( { model | state = Form <| Error "An error occurred." }, Cmd.none )

        ClickedLogIn ->
            ( model, Route.push model.key Route.Login )


view : ResetPasswordTokens -> Model -> Element Msg
view tokens model =
    case model.state of
        Form state ->
            column UI.modalAttributes
                [ text tokens.resetYourPassword
                , case state of
                    Default ->
                        none

                    Error errorMessage ->
                        paragraph [ Font.color Color.red600 ] [ text errorMessage ]

                    PasswordError error ->
                        paragraph [ Font.color Color.red600 ] [ text <| tokens.passwordErrorDescription error ]
                , Input.newPassword []
                    { onChange = DidInputPassword
                    , text = model.password
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.password
                    , show = False
                    }
                , Input.newPassword []
                    { onChange = DidInputConfirmPassword
                    , text = model.confirmPassword
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.confirmYourPassword
                    , show = False
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedReset
                        , label = text tokens.resetPassword
                        }
                ]

        Success ->
            column UI.modalAttributes
                [ paragraph []
                    [ text tokens.yourPasswordHasBeenSuccessfullyReset
                    ]
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedLogIn
                        , label = text tokens.logIn
                        }
                ]


subscriptions : Sub Msg
subscriptions =
    Password.subscription GotPassword
