module CreateAccount exposing (Model, Msg, init, update, view)

import Api
import Auth
import Element
    exposing
        ( Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , none
        , px
        , rgb
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Http
import UI


type alias Model =
    { host : String
    , email : String
    , password : String
    , confirmPassword : String
    , state : State
    }


init : String -> Model
init host =
    { host = host
    , email = ""
    , password = ""
    , confirmPassword = ""
    , state = Default
    }


type State
    = Default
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
                ( model, Cmd.none )

            else
                case Auth.makeAuth model.email model.password of
                    Ok auth ->
                        ( model, Api.createAccount model.host auth (Result.mapError makeError >> DidCreateAccount) )

                    Err _ ->
                        ( model, Cmd.none )

        DidCreateAccount (Ok _) ->
            ( model, Cmd.none )

        DidCreateAccount (Err error) ->
            ( { model | state = Error error }, Cmd.none )


view : Model -> Element Msg
view model =
    column [ centerX, centerY, spacing 30, width (px 350) ]
        [ text "Create your account"
        , case model.state of
            Default ->
                none

            Error UserAlreadyExists ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An error occurred: user already exists."

            Error BadRequest ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An error occurred: bad request."

            Error (Other _) ->
                el [ Font.color <| rgb 213 0 0 ] <| text "An unknown error occurred."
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
