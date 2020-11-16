module Main exposing (main)

import Api
import Browser exposing (Document, UrlRequest)
import Browser.Navigation exposing (Key)
import CreateAccount
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , height
        , layout
        , none
        , paragraph
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import ForgotPassword
import Home
import Host exposing (Host)
import Http exposing (Error)
import Landing
import Language
import Login
import ResetPassword
import Route exposing (Route)
import Session exposing (Session(..))
import UI
import Url exposing (Url)
import User exposing (User)


type alias Model =
    { key : Key
    , page : Page
    , host : Host
    , session : Session
    }


type Page
    = Landing
    | CreateAccount CreateAccount.Model
    | Login Login.Model
    | Redirect
    | Home Home.Model
    | ForgotPassword ForgotPassword.Model
    | EmailVerification
    | ResetPassword ResetPassword.Model


init : String -> Url -> Key -> ( Model, Cmd Msg )
init hostString url key =
    let
        host =
            Host.make hostString
    in
    ( { key = key
      , host = host
      , page = Redirect
      , session = Out
      }
    , Api.connect host <| DidConnect <| Route.parse url
    )


type Msg
    = DidConnect (Maybe Route) (Result Error User)
    | UrlChanged Url
    | ClickedLink UrlRequest
    | GotLandingMsg Landing.Msg
    | GotCreateAccountMsg CreateAccount.Msg
    | GotLoginMsg Login.Msg
    | GotHomeMsg Home.Msg
    | GotForgotPasswordMsg ForgotPassword.Msg
    | GotResetPasswordMsg ResetPassword.Msg
    | DidVerifyEmail (Result Error ())
    | ClickedLogIn


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    let
        _ =
            Debug.log "msg" msg
    in
    case ( model.page, msg ) of
        ( _, DidConnect mRoute (Ok user) ) ->
            changeRoute mRoute { model | session = In user }

        ( _, DidConnect mRoute (Err _) ) ->
            changeRoute mRoute model

        ( _, UrlChanged url ) ->
            changeRoute (Route.parse url) model

        ( _, ClickedLink urlRequest ) ->
            case urlRequest of
                Browser.Internal url ->
                    case Route.parse url of
                        Just route ->
                            ( model, Route.push model.key route )

                        Nothing ->
                            ( model, Cmd.none )

                Browser.External href ->
                    ( model, Browser.Navigation.load href )

        ( Login subModel, GotLoginMsg subMsg ) ->
            let
                ( m, session, cmd ) =
                    Login.update subMsg subModel model.session
            in
            ( m, cmd )
                |> updateWith { model | session = session } Login GotLoginMsg

        ( CreateAccount subModel, GotCreateAccountMsg subMsg ) ->
            CreateAccount.update subMsg subModel
                |> updateWith model CreateAccount GotCreateAccountMsg

        ( _, GotLandingMsg subMsg ) ->
            ( model, Cmd.map GotLandingMsg <| Landing.update subMsg model.key )

        ( ForgotPassword subModel, GotForgotPasswordMsg subMsg ) ->
            ForgotPassword.update subMsg subModel
                |> updateWith model ForgotPassword GotForgotPasswordMsg

        ( ResetPassword subModel, GotResetPasswordMsg subMsg ) ->
            ResetPassword.update subMsg subModel
                |> updateWith model ResetPassword GotResetPasswordMsg

        ( Home subModel, GotHomeMsg subMsg ) ->
            Home.update subMsg subModel model.session
                |> updateWithSession model Home GotHomeMsg

        ( _, DidVerifyEmail (Ok _) ) ->
            ( { model | page = EmailVerification }, Cmd.none )

        ( _, DidVerifyEmail (Err _) ) ->
            ( model, Route.pushHome model.key )

        ( _, ClickedLogIn ) ->
            ( model, Route.push model.key Route.Login )

        _ ->
            ( model, Cmd.none )


changeRoute : Maybe Route -> Model -> ( Model, Cmd Msg )
changeRoute mRoute model =
    let
        key =
            model.key

        host =
            model.host

        _ =
            Debug.log "mRoute" mRoute
    in
    case model.session of
        In user ->
            case mRoute of
                Just (Route.Home subRoute) ->
                    Home.init key host user subRoute
                        |> updateWith model Home GotHomeMsg

                _ ->
                    ( { model | page = Redirect }, Route.pushHome key )

        Out ->
            case mRoute of
                Just (Route.Home _) ->
                    ( { model | page = Landing }, Cmd.none )

                Just Route.CreateAccount ->
                    ( { model | page = CreateAccount <| CreateAccount.init key host }, Cmd.none )

                Just Route.Login ->
                    ( { model | page = Login <| Login.init key host }, Cmd.none )

                Just Route.ForgotPassword ->
                    ( { model | page = ForgotPassword <| ForgotPassword.init host }, Cmd.none )

                Just (Route.VerifyEmail (Just token) (Just email)) ->
                    ( { model | page = Redirect }, Api.verifyEmail model.host email token DidVerifyEmail )

                Just (Route.ResetPassword (Just token) (Just email)) ->
                    ( { model | page = ResetPassword <| ResetPassword.init key host email token }, Cmd.none )

                _ ->
                    ( { model | page = Redirect }, Route.pushHome key )


updateWith : Model -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Cmd Msg )
updateWith model toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, Cmd.map toMsg cmd )


updateWithSession : Model -> (m -> Page) -> (msg -> Msg) -> ( m, Session, Cmd msg ) -> ( Model, Cmd Msg )
updateWithSession model toPage toMsg ( m, session, cmd ) =
    ( { model | page = toPage m, session = session }, Cmd.map toMsg cmd )


view : Model -> Document Msg
view model =
    wrap <| document model


wrap : { title : String, body : Element Msg } -> Document Msg
wrap { title, body } =
    { title = title
    , body =
        [ layout
            [ width fill
            , height fill
            , Font.size 16
            , Font.family [ Font.typeface "Roboto", Font.sansSerif ]
            , Font.letterSpacing 1
            ]
            body
        ]
    }


document : Model -> { title : String, body : Element Msg }
document model =
    let
        tokens =
            Language.tokens Language.FR
    in
    case model.page of
        Landing ->
            { title = "Notebook"
            , body = Landing.view tokens.landing |> Element.map GotLandingMsg
            }

        CreateAccount m ->
            { title = "Create account"
            , body = CreateAccount.view m |> Element.map GotCreateAccountMsg
            }

        Login m ->
            { title = "Login"
            , body = Login.view tokens.login m |> Element.map GotLoginMsg
            }

        Redirect ->
            { title = "..."
            , body = none
            }

        Home m ->
            { title = "Notebook"
            , body = Home.view tokens.home m |> Element.map GotHomeMsg
            }

        ForgotPassword m ->
            { title = "Forgot password"
            , body = ForgotPassword.view m |> Element.map GotForgotPasswordMsg
            }

        EmailVerification ->
            { title = "Email verification"
            , body =
                column UI.cardAttributes
                    [ paragraph [] [ text "Your email has been successfully verified." ]
                    , el [ alignRight ] <|
                        Input.button UI.buttonAttributes
                            { onPress = Just ClickedLogIn
                            , label = text "Log in"
                            }
                    ]
            }

        ResetPassword m ->
            { title = "Reset password"
            , body = ResetPassword.view m |> Element.map GotResetPasswordMsg
            }


main : Program String Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = \_ -> Sub.none
        , onUrlChange = UrlChanged
        , onUrlRequest = ClickedLink
        }
