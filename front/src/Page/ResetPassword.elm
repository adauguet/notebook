module Page.ResetPassword exposing
    ( FormState(..)
    , Model
    , Msg
    , State(..)
    , init
    , update
    , view
    )

import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , maximum
        , minimum
        , none
        , padding
        , paragraph
        , px
        , spacing
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input exposing (defaultCheckbox)
import Email exposing (Email)
import Host exposing (Host)
import Http exposing (Error)
import Password
import ResetToken exposing (ResetToken)
import Route
import Tokens exposing (ResetPasswordTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , email : Email
    , token : ResetToken
    , password : String
    , confirmPassword : String
    , state : State
    , showPassword : Bool
    }


type State
    = Form FormState
    | Success


type FormState
    = Default
    | ErrorPasswordsDoNotMatch
    | ErrorCouldNotResetPassword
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
    , showPassword = False
    }


type Msg
    = DidInputPassword String
    | DidInputConfirmPassword String
    | ClickedReset
    | DidResetPassword (Result Error ())
    | ClickedLogIn
    | CheckedShowPassword Bool


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputPassword password ->
            ( { model | password = password }, Cmd.none )

        DidInputConfirmPassword confirmPassword ->
            ( { model | confirmPassword = confirmPassword }, Cmd.none )

        ClickedReset ->
            if model.password /= model.confirmPassword then
                ( { model | state = Form ErrorPasswordsDoNotMatch }, Cmd.none )

            else
                case Password.make (Email.raw model.email) model.password of
                    Ok password ->
                        ( model, Api.resetPassword model.host model.email password model.token DidResetPassword )

                    Err error ->
                        ( { model | state = Form <| PasswordError error }, Cmd.none )

        DidResetPassword (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidResetPassword (Err _) ->
            ( { model | state = Form <| ErrorCouldNotResetPassword }, Cmd.none )

        ClickedLogIn ->
            ( model, Route.push model.key Route.Login )

        CheckedShowPassword isChecked ->
            ( { model | showPassword = isChecked }, Cmd.none )


view : Device -> ResetPasswordTokens -> Model -> Element Msg
view device tokens model =
    let
        contentView =
            case model.state of
                Form state ->
                    formContentView tokens model state

                Success ->
                    successContentView tokens
    in
    case device.class of
        Phone ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width <| maximum 450 <| fill, padding 20 ] <|
                    contentView

        _ ->
            el [ width fill, height fill, Background.color Color.gray700 ] <|
                column [ centerX, centerY, spacing 30, Border.rounded 5, UI.shadowLg, padding 50, Background.color Color.white, width <| px 500 ] <|
                    contentView


formContentView : ResetPasswordTokens -> Model -> FormState -> List (Element Msg)
formContentView tokens model state =
    [ column [ spacing 20 ]
        [ UI.logo 22
        , paragraph [ Font.size 20 ] [ text "Réinitialisation de votre mot de passe" ]
        , paragraph [ Font.bold ] [ text <| Email.raw model.email ]
        ]
    , case state of
        Default ->
            none

        ErrorPasswordsDoNotMatch ->
            paragraph [ Font.color Color.red600 ] [ text "Les mots de passe ne sont pas identiques." ]

        ErrorCouldNotResetPassword ->
            paragraph [ Font.color Color.red600 ] [ text "Une erreur est survenue." ]

        PasswordError error ->
            paragraph [ Font.color Color.red600 ] [ text <| Password.errorDescription tokens.passwordErrorTokens error ]
    , column [ width fill, spacing 15 ]
        [ column [ width fill, spacing 5 ]
            [ wrappedRow [ spacing 10, width fill ]
                [ Input.newPassword [ width <| minimum 160 <| fill ]
                    { onChange = DidInputPassword
                    , text = model.password
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.password
                    , show = model.showPassword
                    }
                , Input.newPassword [ width <| minimum 160 <| fill ]
                    { onChange = DidInputConfirmPassword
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
    , el [ alignRight ] <|
        Input.button UI.buttonAttributes
            { onPress = Just ClickedReset
            , label = text tokens.resetPassword
            }
    ]


successContentView : ResetPasswordTokens -> List (Element Msg)
successContentView tokens =
    [ column [ centerX, spacing 30 ]
        [ UI.faIcon
            [ centerX
            , Font.color Color.green600
            , Font.size 36
            ]
            "fas fa-check-circle"
        , paragraph [ Font.center ]
            [ text tokens.yourPasswordHasBeenSuccessfullyReset
            ]
        ]
    , el [ centerX ] <|
        Input.button UI.buttonAttributes
            { onPress = Just ClickedLogIn
            , label = text tokens.logIn
            }
    ]
