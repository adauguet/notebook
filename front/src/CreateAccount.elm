module CreateAccount exposing (Model, Msg, init, update, view)

import Api
import Auth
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
import Email_ as Email
import Http
import Password
import UI


type alias Model =
    { key : Key
    , host : String
    , email : String
    , password : String
    , confirmPassword : String
    , state : State
    }


init : Key -> String -> Model
init key host =
    { key = key
    , host = host
    , email = ""
    , password = ""
    , confirmPassword = ""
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
    = OnInputEmail String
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
                case ( Email.make model.email, Password.make model.password ) of
                    ( Ok email, Ok password ) ->
                        ( { model | state = Loading }
                        , Api.createAccount model.host (Auth.Auth email password) (Result.mapError makeError >> DidCreateAccount)
                        )

                    ( Ok _, Err error ) ->
                        ( { model | state = Form <| Error <| AuthIsInvalid error }, Cmd.none )

                    ( Err error, Ok _ ) ->
                        ( { model | state = Form <| Error <| AuthIsInvalid error }, Cmd.none )

                    ( Err error1, Err error2 ) ->
                        ( { model | state = Form <| Error <| AuthIsInvalid <| String.join " " [ error1, error2 ] }, Cmd.none )

        DidCreateAccount (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidCreateAccount (Err error) ->
            ( { model | state = Form <| Error error }, Cmd.none )


view : Model -> Element Msg
view model =
    case model.state of
        Form formState ->
            column UI.cardAttributes
                [ text "Create your account"
                , case formState of
                    Initial ->
                        none

                    Error error ->
                        el [ Font.color UI.red ] <| text <| errorDescription error
                , Input.email []
                    { onChange = OnInputEmail
                    , text = model.email
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text "Email"
                    }
                , Input.newPassword []
                    { onChange = OnInputPassword
                    , text = model.password
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text "Password"
                    , show = False
                    }
                , Input.newPassword []
                    { onChange = OnInputConfirmPassword
                    , text = model.confirmPassword
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text "Confirm your password"
                    , show = False
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just OnClickCreateAccount
                        , label = text "Create account"
                        }
                ]

        Loading ->
            column UI.cardAttributes
                [ text "Creating your account ..." ]

        Success ->
            column UI.cardAttributes
                [ paragraph [] [ text "We send a confirmation email." ]
                , paragraph [] [ text "Please check your inbox and confirm your email." ]
                ]
