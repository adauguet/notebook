module Main exposing (main)

import Api
import Browser exposing (Document, UrlRequest)
import Browser.Events exposing (onResize)
import Browser.Navigation exposing (Key)
import CardDAVHost exposing (CardDAVHost)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Device
        , Element
        , alignRight
        , classifyDevice
        , column
        , el
        , fill
        , height
        , inFront
        , layout
        , none
        , paragraph
        , rgba255
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Element.Input as Input
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import Language
import Origin exposing (Origin)
import Page.CGU as CGU
import Page.CreateAccount as CreateAccount
import Page.ForgotPassword as ForgotPassword
import Page.Form as Form
import Page.Home as Home
import Page.Landing as Landing
import Page.Legal as Legal
import Page.Login as Login
import Page.Onboarding as Onboarding
import Page.ResetPassword as ResetPassword
import Route exposing (Route)
import Session exposing (Session(..))
import Tokens exposing (Tokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import Url exposing (Url)


type alias Model =
    { key : Key
    , page : Page
    , host : Host
    , origin : Origin
    , cardDAVHost : CardDAVHost
    , defaultAuth :
        { email : String
        , password : String
        }
    , session : Session
    , device : Device
    }


type Page
    = Landing
    | CreateAccount CreateAccount.Model
    | Onboarding Onboarding.Model
    | Login Login.Model
    | Redirect
    | Home Home.Model
    | ForgotPassword ForgotPassword.Model
    | EmailVerification
    | ResetPassword ResetPassword.Model
    | Legal
    | CGU
    | Form Form.Model


init : Flags -> Url -> Key -> ( Model, Cmd Msg )
init { originString, hostString, cardDAVHostString, defaultAuth, window } url key =
    let
        host =
            Host.make hostString

        cardDAVHost =
            CardDAVHost.make cardDAVHostString
    in
    ( { key = key
      , host = host
      , origin = Origin.make originString
      , cardDAVHost = cardDAVHost
      , defaultAuth = defaultAuth
      , page = Redirect
      , session = Out
      , device = classifyDevice window
      }
    , Api.connect host <| DidConnect <| Route.parse url
    )


type Msg
    = DidConnect (Maybe Route) (Result Error CurrentUser)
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
    | GotDevice Device
    | GotFormMsg Form.Msg


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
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
            ( model, Cmd.none )

        ( _, ClickedLogIn ) ->
            ( model, Route.push model.key Route.Login )

        ( _, GotDevice device ) ->
            ( { model | device = device }, Cmd.none )

        ( Form subModel, GotFormMsg subMsg ) ->
            Form.update subMsg subModel
                |> updateWith model Form GotFormMsg

        _ ->
            ( model, Cmd.none )


changeRoute : Maybe Route -> Model -> ( Model, Cmd Msg )
changeRoute mRoute model =
    let
        key =
            model.key

        host =
            model.host
    in
    case model.session of
        In user ->
            case mRoute of
                Just (Route.Home subRoute) ->
                    case model.page of
                        Home homeModel ->
                            Home.updateRoute homeModel model.session subRoute
                                |> updateWithSession model Home GotHomeMsg

                        _ ->
                            Home.init key model.origin host model.cardDAVHost user subRoute
                                |> updateWith model Home GotHomeMsg

                Just Route.Legal ->
                    ( { model | page = Legal }, Cmd.none )

                Just Route.CGU ->
                    ( { model | page = CGU }, Cmd.none )

                Just Route.Onboarding ->
                    ( { model | page = Onboarding <| Onboarding.init key host }, Cmd.none )

                Just (Route.Form uuid) ->
                    let
                        ( m, cmd ) =
                            Form.init host uuid
                    in
                    ( { model | page = Form m }, Cmd.map GotFormMsg cmd )

                _ ->
                    ( { model | page = Redirect }, Route.pushHome key Route.Contacts )

        Out ->
            case mRoute of
                Just Route.Legal ->
                    ( { model | page = Legal }, Cmd.none )

                Just Route.CGU ->
                    ( { model | page = CGU }, Cmd.none )

                Just (Route.Home Route.Contacts) ->
                    ( { model | page = Landing }, Cmd.none )

                Just (Route.Home _) ->
                    ( { model | page = Redirect }, Route.replaceByHome key Route.Contacts )

                Just Route.CreateAccount ->
                    ( { model | page = CreateAccount <| CreateAccount.init key host }, Cmd.none )

                Just Route.Login ->
                    ( { model | page = Login <| Login.init key host model.defaultAuth }, Cmd.none )

                Just Route.ForgotPassword ->
                    ( { model | page = ForgotPassword <| ForgotPassword.init host }, Cmd.none )

                Just (Route.VerifyEmail (Just token) (Just email)) ->
                    ( { model | page = Redirect }, Api.verifyEmail model.host email token DidVerifyEmail )

                Just (Route.ResetPassword (Just token) (Just email)) ->
                    ( { model | page = ResetPassword <| ResetPassword.init key host email token }, Cmd.none )

                Just (Route.Form uuid) ->
                    let
                        ( m, cmd ) =
                            Form.init host uuid
                    in
                    ( { model | page = Form m }, Cmd.map GotFormMsg cmd )

                _ ->
                    ( { model | page = Redirect }, Route.push key Route.Login )


updateWith : Model -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Cmd Msg )
updateWith model toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, Cmd.map toMsg cmd )


updateWithSession : Model -> (m -> Page) -> (msg -> Msg) -> ( m, Session, Cmd msg ) -> ( Model, Cmd Msg )
updateWithSession model toPage toMsg ( m, session, cmd ) =
    ( { model | page = toPage m, session = session }, Cmd.map toMsg cmd )


view : Model -> Document Msg
view model =
    let
        tokens =
            Language.tokens Language.FR
    in
    wrap tokens model <| document tokens model


wrap : Tokens -> Model -> { title : String, body : Element Msg } -> Document Msg
wrap tokens model { title, body } =
    { title = title
    , body =
        [ layout
            [ width fill
            , height fill
            , Font.size 16
            , Font.family [ Font.typeface "Nunito", Font.sansSerif ]
            , inFront <| Maybe.withDefault none <| Maybe.map overlay <| modal tokens model
            , Background.color Color.white
            ]
            body
        ]
    }


modal : Tokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.page of
        Home subModel ->
            Home.modal tokens.homeTokens subModel
                |> Maybe.map (Element.map GotHomeMsg)

        _ ->
            Nothing


overlay : Element Msg -> Element Msg
overlay element =
    el
        [ width fill
        , height fill
        , Background.color <| rgba255 0 0 0 0.2
        ]
        element


document : Tokens -> Model -> { title : String, body : Element Msg }
document tokens model =
    case model.page of
        Landing ->
            { title = tokens.titlesTokens.corepertoire
            , body = Landing.view model.device tokens.landingTokens |> Element.map GotLandingMsg
            }

        CreateAccount m ->
            { title = tokens.titlesTokens.createAccount
            , body = CreateAccount.view model.device tokens.createAccountTokens m |> Element.map GotCreateAccountMsg
            }

        Onboarding m ->
            { title = tokens.titlesTokens.onboarding
            , body = Onboarding.view m
            }

        Login m ->
            { title = tokens.titlesTokens.login
            , body = Login.view model.device tokens.loginTokens m |> Element.map GotLoginMsg
            }

        Redirect ->
            { title = tokens.titlesTokens.redirect
            , body = none
            }

        Home m ->
            { title = tokens.titlesTokens.home
            , body = Home.view model.device tokens.homeTokens m |> Element.map GotHomeMsg
            }

        ForgotPassword m ->
            { title = tokens.titlesTokens.forgotPassword
            , body = ForgotPassword.view model.device tokens.forgotPasswordTokens m |> Element.map GotForgotPasswordMsg
            }

        EmailVerification ->
            { title = tokens.titlesTokens.emailVerification
            , body =
                el [ width fill, height fill, Background.color Color.gray700 ] <|
                    column UI.modalAttributes
                        [ paragraph [] [ text tokens.emailVerificationTokens.yourEmailHasBeenSuccessfullyVerified ]
                        , el [ alignRight ] <|
                            Input.button UI.buttonAttributes
                                { onPress = Just ClickedLogIn
                                , label = text tokens.emailVerificationTokens.logIn
                                }
                        ]
            }

        ResetPassword m ->
            { title = tokens.titlesTokens.resetPassword
            , body = ResetPassword.view model.device tokens.resetPasswordTokens m |> Element.map GotResetPasswordMsg
            }

        Legal ->
            { title = tokens.titlesTokens.legal
            , body = Legal.view
            }

        CGU ->
            { title = tokens.titlesTokens.termsOfUse
            , body = CGU.view
            }

        Form m ->
            { title = tokens.titlesTokens.form
            , body = Form.view model.device m |> Element.map GotFormMsg
            }


type alias Flags =
    { originString : String
    , hostString : String
    , cardDAVHostString : String
    , defaultAuth :
        { email : String
        , password : String
        }
    , window :
        { height : Int
        , width : Int
        }
    }


main : Program Flags Model Msg
main =
    Browser.application
        { init = init
        , view = view
        , update = update
        , subscriptions = subscriptions
        , onUrlChange = UrlChanged
        , onUrlRequest = ClickedLink
        }


subscriptions : Model -> Sub Msg
subscriptions model =
    Sub.batch
        [ onDevice GotDevice
        , case model.page of
            CreateAccount m ->
                CreateAccount.subscriptions m
                    |> Sub.map GotCreateAccountMsg

            ForgotPassword m ->
                ForgotPassword.subscriptions m
                    |> Sub.map GotForgotPasswordMsg

            Login m ->
                Login.subscriptions m
                    |> Sub.map GotLoginMsg

            _ ->
                Sub.none
        ]



-- responsiveness


onDevice : (Device -> msg) -> Sub msg
onDevice msg =
    onResize (\w h -> classifyDevice { width = w, height = h })
        |> Sub.map msg
