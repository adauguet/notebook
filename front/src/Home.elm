module Home exposing (Model, Msg(..), Page(..), init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Contacts
import Element
    exposing
        ( Attribute
        , Element
        , alignBottom
        , alignRight
        , alignTop
        , column
        , el
        , fill
        , height
        , inFront
        , mouseOver
        , none
        , padding
        , paddingXY
        , paragraph
        , rgb255
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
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
import UI.Color as UI
import User exposing (User)


type alias Model =
    { key : Key
    , host : String
    , page : Page
    , email : String
    , password : String
    , user : User
    , modal : Modal
    }


type Page
    = RequestsSent RequestsSent.Model
    | RequestsReceived RequestsReceived.Model
    | Contacts Contacts.Model


type Modal
    = None
    | Delete
    | Search Search.Model


init : Key -> String -> User -> Route -> ( Model, Cmd Msg )
init key host user route =
    let
        ( page, cmd ) =
            case route of
                Route.Contacts ->
                    Contacts.init host |> lift Contacts GotContactsMsg

                Route.RequestsSent ->
                    RequestsSent.init host |> lift RequestsSent GotRequestsSentMsg

                Route.RequestsReceived ->
                    RequestsReceived.init host |> lift RequestsReceived GotRequestsReceivedMsg
    in
    ( { key = key
      , host = host
      , page = page
      , modal = None
      , email = ""
      , password = ""
      , user = user
      }
    , cmd
    )


lift : (a -> b) -> (msg -> Msg) -> ( a, Cmd msg ) -> ( b, Cmd Msg )
lift toPage toMsg ( m, cmd ) =
    ( toPage m, Cmd.map toMsg cmd )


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
    | ClickedContacts
    | GotContactsMsg Contacts.Msg


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host DidLogout )

        DidLogout _ ->
            ( model, Out, Route.pushHome model.key )

        ClickedDeleteAccount ->
            ( { model | modal = Delete }, session, Cmd.none )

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
                    ( model, session, Api.deleteAccount model.host (Auth.Auth email password) DidDeleteAccount )

                _ ->
                    ( model, session, Cmd.none )

        ClickedCancel ->
            ( { model | modal = None }, session, Cmd.none )

        ClickedSearch ->
            Search.init model.key model.host
                |> updateModalWith model session Search GotSearchMsg

        GotSearchMsg subMsg ->
            case model.modal of
                Search subModel ->
                    Search.update subMsg subModel
                        |> updateModalWith model session Search GotSearchMsg

                _ ->
                    ( model, session, Cmd.none )

        ClickedRequestsSent ->
            ( model, session, Route.push model.key <| Route.Home Route.RequestsSent )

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

        ClickedContacts ->
            ( model, session, Route.push model.key <| Route.Home Route.Contacts )

        GotContactsMsg subMsg ->
            case model.page of
                Contacts subModel ->
                    Contacts.update subMsg subModel
                        |> updateWith model session Contacts GotContactsMsg

                _ ->
                    ( model, session, Cmd.none )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


updateModalWith : Model -> Session -> (m -> Modal) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateModalWith model session toModal toMsg ( m, cmd ) =
    ( { model | modal = toModal m }, session, Cmd.map toMsg cmd )


view : Model -> Element Msg
view model =
    let
        modal_ =
            case model.modal of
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
        , spacing 20
        , inFront modal_
        ]
        [ row [ alignRight, spacing 30, padding 10 ]
            [ text model.user.firstName
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedLogout
                , label = text "Log out"
                }
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ spacing 20, height fill ]
                [ el [ paddingXY 10 0 ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedSearch
                        , label = text "New contact"
                        }
                , column [ spacing 5 ]
                    [ Input.button
                        (menuButtonAttributes
                            (case model.page of
                                Contacts _ ->
                                    True

                                _ ->
                                    False
                            )
                        )
                        { onPress = Just ClickedContacts
                        , label = text "Contacts"
                        }
                    , Input.button
                        (menuButtonAttributes
                            (case model.page of
                                RequestsSent _ ->
                                    True

                                _ ->
                                    False
                            )
                        )
                        { onPress = Just ClickedRequestsSent
                        , label = text "Requests sent"
                        }
                    , Input.button
                        (menuButtonAttributes
                            (case model.page of
                                RequestsReceived _ ->
                                    True

                                _ ->
                                    False
                            )
                        )
                        { onPress = Just ClickedRequestsReceived
                        , label = text "Requests received"
                        }
                    ]
                , el [ alignBottom, paddingXY 10 10 ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedDeleteAccount
                        , label = text "Delete account"
                        }
                ]
            , column [ alignTop, width fill, padding 20 ]
                [ case model.page of
                    RequestsSent m ->
                        RequestsSent.view m |> Element.map GotRequestsSentMsg

                    RequestsReceived m ->
                        RequestsReceived.view m |> Element.map GotRequestsReceivedMsg

                    Contacts m ->
                        Contacts.view m |> Element.map GotContactsMsg
                ]
            ]
        ]


menuButtonAttributes : Bool -> List (Attribute msg)
menuButtonAttributes isSelected =
    if isSelected then
        [ paddingXY 30 10
        , Font.color <| rgb255 32 33 36
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , Background.color <| rgb255 244 242 240
        ]

    else
        [ paddingXY 30 10
        , Font.color <| rgb255 32 33 36
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , mouseOver [ Background.color <| rgb255 244 242 240 ]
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
