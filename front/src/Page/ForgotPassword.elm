module Page.ForgotPassword exposing (Model, Msg, init, subscriptions, update, view)

import Api
import Browser.Events exposing (onAnimationFrameDelta)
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
        , padding
        , paragraph
        , rotate
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import Host exposing (Host)
import Http
import Tokens exposing (ForgotPasswordErrorTokens, ForgotPasswordTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , email : String
    , state : State
    }


type State
    = Initial
    | Loading Float
    | Success Email
    | Error Error


type Error
    = Email Email.Error
    | Network Http.Error


errorDescription : ForgotPasswordErrorTokens -> Error -> String
errorDescription tokens error =
    case error of
        Email e ->
            Email.errorDescription tokens.email e

        Network _ ->
            tokens.network


init : Host -> Model
init host =
    { host = host
    , email = ""
    , state = Initial
    }


type Msg
    = OnInputEmail String
    | ClickedSend
    | DidForgotPassword Email (Result Http.Error ())
    | GotAngle Float


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        OnInputEmail email ->
            ( { model | email = email }, Cmd.none )

        ClickedSend ->
            case Email.make model.email of
                Ok email ->
                    ( { model | state = Loading 0 }, Api.forgotPassword model.host email <| DidForgotPassword email )

                Err error ->
                    ( { model | state = Error <| Email error }, Cmd.none )

        DidForgotPassword email (Ok _) ->
            ( { model | state = Success email }, Cmd.none )

        DidForgotPassword _ (Err error) ->
            ( { model | state = Error <| Network error }, Cmd.none )

        GotAngle angle ->
            case model.state of
                Loading step ->
                    ( { model | state = Loading <| angle + step }, Cmd.none )

                _ ->
                    ( model, Cmd.none )


view : Device -> ForgotPasswordTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView tokens model

        _ ->
            case model.state of
                Initial ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column
                            [ centerX
                            , centerY
                            , spacing 30
                            , Border.rounded 5
                            , UI.shadowLg
                            , padding 50
                            , Background.color Color.white
                            , width <| maximum 450 <| fill
                            ]
                            (initialContentView model tokens)

                Loading angle ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column
                            [ centerX
                            , centerY
                            , spacing 30
                            , Border.rounded 5
                            , UI.shadowLg
                            , padding 50
                            , Background.color Color.white
                            , width <| maximum 450 <| fill
                            ]
                            (loadingContentView tokens angle)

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
                            , width <| maximum 450 <| fill
                            ]
                            (successContentView email)

                Error error ->
                    el [ width fill, height fill, Background.color Color.gray700 ] <|
                        column
                            [ centerX
                            , centerY
                            , spacing 30
                            , Border.rounded 5
                            , UI.shadowLg
                            , padding 50
                            , Background.color Color.white
                            , width <| maximum 450 <| fill
                            ]
                            (errorContentView tokens model.email error)


phoneView : ForgotPasswordTokens -> Model -> Element Msg
phoneView tokens model =
    case model.state of
        Initial ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width <| maximum 450 <| fill, padding 20 ] <|
                    initialContentView model tokens

        Loading angle ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width <| maximum 450 <| fill, padding 20 ]
                    (loadingContentView tokens angle)

        Success email ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width <| maximum 450 <| fill, padding 20 ]
                    (successContentView email)

        Error error ->
            el [ Background.color Color.white, width fill, height fill ] <|
                column [ centerX, centerY, spacing 30, width <| maximum 450 <| fill, padding 20 ]
                    (errorContentView tokens model.email error)


initialContentView : Model -> ForgotPasswordTokens -> List (Element Msg)
initialContentView model tokens =
    [ column [ spacing 20 ]
        [ UI.logo 22
        , paragraph [ Font.size 20 ] [ text "Réinitialisation de votre mot de passe" ]
        ]
    , paragraph [] [ text "Pour réinitialiser votre mot de passe, veuillez entrer l'adresse email associée à votre compte." ]
    , Input.email []
        { onChange = OnInputEmail
        , text = model.email
        , placeholder = Nothing
        , label = Input.labelAbove [] <| text tokens.email
        }
    , el [ alignRight ] <|
        Input.button UI.buttonAttributes
            { onPress = Just ClickedSend
            , label = text tokens.resetPassword
            }
    ]


errorContentView : ForgotPasswordTokens -> String -> Error -> List (Element Msg)
errorContentView tokens email error =
    [ column [ spacing 20 ]
        [ UI.logo 22
        , paragraph [ Font.size 20 ] [ text "Réinitialisation de votre mot de passe" ]
        ]
    , paragraph [] [ text "Pour réinitialiser votre mot de passe, veuillez entrer l'adresse email associée à votre compte." ]
    , el [ Font.color Color.red600 ] <| text <| errorDescription tokens.errors error
    , Input.email []
        { onChange = OnInputEmail
        , text = email
        , placeholder = Nothing
        , label = Input.labelAbove [] <| text tokens.email
        }
    , el [ alignRight ] <|
        Input.button UI.buttonAttributes
            { onPress = Just ClickedSend
            , label = text tokens.resetPassword
            }
    ]


loadingContentView : ForgotPasswordTokens -> Float -> List (Element Msg)
loadingContentView tokens angle =
    [ UI.faIcon [ rotate angle, centerX, Font.size 24, Font.color Color.cr_blue500 ] "fas fa-spinner"
    , el [ centerX ] <| text tokens.resettingYourPassword
    ]


successContentView : Email -> List (Element Msg)
successContentView email =
    [ UI.faIcon
        [ centerX
        , Font.color Color.green600
        , Font.size 36
        ]
        "fas fa-check-circle"
    , paragraph []
        [ text "Un email de réinitialisation a été envoyé à l'adresse "
        , el [ Font.bold ] <| text <| Email.raw email
        , text "."
        ]
    , paragraph [] [ text "Merci de cliquer sur lien contenu dans le mail afin de réinitialiser votre mot de passe." ]
    ]


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.state of
        Loading _ ->
            onAnimationFrameDelta (\f -> f / 4 |> degrees) |> Sub.map GotAngle

        _ ->
            Sub.none
