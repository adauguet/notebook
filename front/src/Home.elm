module Home exposing (Model, Msg(..), Page(..), init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignBottom
        , alignRight
        , alignTop
        , column
        , el
        , fill
        , height
        , inFront
        , none
        , padding
        , paddingXY
        , paragraph
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Input as Input
import Email_ as Email
import Home.Route as Route exposing (Route(..))
import Http exposing (Error)
import Password
import RequestsReceived
import RequestsSent
import Route
import Search
import Session exposing (Session(..))
import UI
import User exposing (User)


type alias Model =
    { key : Key
    , host : String
    , page : Page
    , email : String
    , password : String
    , user : User
    }


init : Key -> String -> User -> Route -> ( Model, Cmd Msg )
init key host user route =
    let
        ( page, cmd ) =
            case route of
                Route.Top ->
                    ( Initial, Cmd.none )

                Route.Search ->
                    Search.init key host |> lift Search GotSearchMsg

                Route.Requests ->
                    RequestsSent.init host |> lift RequestsSent GotRequestsSentMsg

                Route.RequestsReceived ->
                    RequestsReceived.init host |> lift RequestsReceived GotRequestsReceivedMsg

                Route.Delete ->
                    ( Delete, Cmd.none )
    in
    ( { key = key
      , host = host
      , page = page
      , email = ""
      , password = ""
      , user = user
      }
    , cmd
    )


lift : (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Page, Cmd Msg )
lift toPage toMsg ( m, cmd ) =
    ( toPage m, Cmd.map toMsg cmd )


type Page
    = Initial
    | Delete
    | Search Search.Model
    | RequestsSent RequestsSent.Model
    | RequestsReceived RequestsReceived.Model


type Msg
    = ClickedLogout
    | DidLogout (Result Error ())
    | ClickedDeleteAccount
    | DidDeleteAccount (Result Error ())
    | DidInputEmail String
    | DidInputPassword String
    | ClickedConfirmDeleteAccount
    | ClickedCancel
    | ClickedSearch
    | GotSearchMsg Search.Msg
    | ClickedRequestsSent
    | GotRequestsSentMsg RequestsSent.Msg
    | ClickedRequestsReceived
    | GotRequestsReceivedMsg RequestsReceived.Msg


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host DidLogout )

        DidLogout _ ->
            ( model, Out, Route.pushHome model.key )

        ClickedDeleteAccount ->
            ( { model | page = Delete }, session, Cmd.none )

        DidDeleteAccount (Ok _) ->
            ( model, Out, Route.pushHome model.key )

        DidDeleteAccount (Err _) ->
            ( model, Out, Route.pushHome model.key )

        DidInputEmail email ->
            ( { model | email = email }, session, Cmd.none )

        DidInputPassword password ->
            ( { model | password = password }, session, Cmd.none )

        ClickedConfirmDeleteAccount ->
            case ( Email.make model.email, Password.make model.password ) of
                ( Ok email, Ok password ) ->
                    let
                        auth =
                            Auth.Auth email password
                    in
                    ( model, session, Api.deleteAccount model.host auth DidDeleteAccount )

                _ ->
                    ( model, session, Cmd.none )

        ClickedCancel ->
            ( { model | page = Initial }, session, Cmd.none )

        ClickedSearch ->
            ( model, session, Route.push model.key <| Route.Home Route.Search )

        GotSearchMsg subMsg ->
            case model.page of
                Search subModel ->
                    let
                        ( m, cmd ) =
                            Search.update subMsg subModel
                    in
                    ( { model | page = Search m }, session, Cmd.map GotSearchMsg cmd )

                _ ->
                    ( model, session, Cmd.none )

        ClickedRequestsSent ->
            ( model, session, Route.push model.key <| Route.Home Route.Requests )

        GotRequestsSentMsg subMsg ->
            case model.page of
                RequestsSent subModel ->
                    RequestsSent.update subMsg subModel
                        |> updateWith model session RequestsSent GotRequestsSentMsg

                _ ->
                    ( model, session, Cmd.none )

        ClickedRequestsReceived ->
            ( model, session, Route.push model.key <| Route.Home Route.RequestsReceived )

        GotRequestsReceivedMsg subMsg ->
            case model.page of
                RequestsReceived subModel ->
                    RequestsReceived.update subMsg subModel
                        |> updateWith model session RequestsReceived GotRequestsReceivedMsg

                _ ->
                    ( model, session, Cmd.none )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


view : Model -> Element Msg
view model =
    let
        modal_ =
            case model.page of
                Delete ->
                    overlay <| deleteView model

                Search m ->
                    overlay <| Element.map GotSearchMsg <| Search.view m

                _ ->
                    none
    in
    column
        [ width fill
        , height fill
        , padding 10
        , spacing 20
        , inFront modal_
        ]
        [ row [ alignRight, spacing 10 ]
            [ text model.user.firstName
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedLogout
                , label = text "Log out"
                }
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ spacing 10, height fill ]
                [ Input.button UI.buttonAttributes
                    { onPress = Just ClickedSearch
                    , label = text "New contact"
                    }
                , el [ paddingXY 20 10 ] <| text "Contacts"
                , Input.button UI.buttonAttributes
                    { onPress = Just ClickedRequestsSent
                    , label = text "Requests sent"
                    }
                , Input.button UI.buttonAttributes
                    { onPress = Just ClickedRequestsReceived
                    , label = text "Requests received"
                    }
                , el [ alignBottom ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedDeleteAccount
                        , label = text "Delete account"
                        }
                ]
            , column [ alignTop, width fill ]
                [ case model.page of
                    RequestsSent m ->
                        RequestsSent.view m |> Element.map GotRequestsSentMsg

                    RequestsReceived m ->
                        RequestsReceived.view m |> Element.map GotRequestsReceivedMsg

                    _ ->
                        none
                ]
            ]
        ]


overlay : Element Msg -> Element Msg
overlay element =
    el
        [ width fill
        , height fill
        , Background.color UI.foo
        ]
        element


deleteView : Model -> Element Msg
deleteView model =
    column UI.cardAttributes
        [ row [ width fill ]
            [ text "Are your absolutely sure?"
            , el [ alignRight ] <|
                Input.button UI.textButtonAttributes
                    { onPress = Just ClickedCancel
                    , label = text "X"
                    }
            ]
        , paragraph [] [ text "Please enter your email and password to confirm." ]
        , Input.email []
            { onChange = DidInputEmail
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Email"
            }
        , Input.currentPassword []
            { onChange = DidInputPassword
            , text = model.password
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Password"
            , show = False
            }
        , el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedConfirmDeleteAccount
                , label = text "Delete my account"
                }
        ]
