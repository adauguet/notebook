module Home exposing (Model, Msg(..), Page(..), init, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Contacts
import Element
    exposing
        ( Attribute
        , Element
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
import Email
import Home.Route as Route exposing (Route(..))
import Host exposing (Host)
import Http exposing (Error)
import Password
import Profile
import RequestsReceived
import RequestsSent
import Route exposing (link)
import Search
import Session exposing (Session(..))
import Tokens exposing (HomeTokens)
import UI
import UI.Color as UI
import User exposing (User)


type alias Model =
    { key : Key
    , host : Host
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
    | Profile Profile.Model


type Modal
    = None
    | Search Search.Model


init : Key -> Host -> User -> Route -> ( Model, Cmd Msg )
init key host user route =
    let
        ( page, cmd ) =
            case route of
                Route.Contacts ->
                    Contacts.init key host |> lift Contacts GotContactsMsg

                Route.RequestsSent ->
                    RequestsSent.init host |> lift RequestsSent GotRequestsSentMsg

                Route.RequestsReceived ->
                    RequestsReceived.init host |> lift RequestsReceived GotRequestsReceivedMsg

                Route.Profile ->
                    Profile.init host user |> lift Profile GotProfileMsg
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
    | DidDeleteAccount (Result Error ())
    | DidInputEmail String
    | DidInputPassword String
    | ClickedConfirmDeleteAccount
    | ClickedCancel
    | ClickedSearch
    | GotSearchMsg Search.Msg
    | DidCloseSearchModal
    | ClickedRequestsSent
    | GotRequestsSentMsg RequestsSent.Msg
    | ClickedRequestsReceived
    | GotRequestsReceivedMsg RequestsReceived.Msg
    | ClickedContacts
    | GotContactsMsg Contacts.Msg
    | GotProfileMsg Profile.Msg


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host DidLogout )

        DidLogout _ ->
            ( model, Out, Route.pushHome model.key )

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
            Search.init model.host
                |> updateModalWith model session Search GotSearchMsg

        GotSearchMsg subMsg ->
            case model.modal of
                Search subModel ->
                    Search.update subMsg subModel
                        |> updateModalWith model session Search GotSearchMsg

                _ ->
                    ( model, session, Cmd.none )

        DidCloseSearchModal ->
            ( { model | modal = None }, session, Cmd.none )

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

        GotProfileMsg subMsg ->
            case model.page of
                Profile subModel ->
                    Profile.update subMsg subModel
                        |> updateWith model session Profile GotProfileMsg

                _ ->
                    ( model, session, Cmd.none )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


updateModalWith : Model -> Session -> (m -> Modal) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateModalWith model session toModal toMsg ( m, cmd ) =
    ( { model | modal = toModal m }, session, Cmd.map toMsg cmd )


modal : HomeTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.page of
        Profile subModel ->
            Profile.modal subModel |> Maybe.map (Element.map GotProfileMsg)

        Contacts subModel ->
            Contacts.modal tokens.contactDetailsTokens subModel |> Maybe.map (Element.map GotContactsMsg)

        _ ->
            Nothing


view : HomeTokens -> Model -> Element Msg
view tokens model =
    let
        modal_ =
            case model.modal of
                Search m ->
                    overlay <| Search.view GotSearchMsg DidCloseSearchModal m

                _ ->
                    none
    in
    column
        [ width fill
        , height fill
        , spacing 20
        , inFront modal_
        , inFront <| Maybe.withDefault none <| Maybe.map overlay <| modal tokens model
        ]
        [ row [ alignRight, spacing 30, padding 10 ]
            [ link []
                { route = Route.Home Route.Profile
                , label = text tokens.profile
                }
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedLogout
                , label = text tokens.logOut
                }
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ spacing 20, height fill ]
                [ el [ paddingXY 10 0 ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedSearch
                        , label = text tokens.newContact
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
                        , label = text tokens.contacts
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
                        , label = text tokens.requestSent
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
                        , label = text tokens.requestReceived
                        }
                    ]
                ]
            , column [ alignTop, width fill, padding 20, height fill ]
                [ case model.page of
                    RequestsSent m ->
                        RequestsSent.view tokens.sentRequestsTokens m |> Element.map GotRequestsSentMsg

                    RequestsReceived m ->
                        RequestsReceived.view tokens.receivedRequestsTokens m |> Element.map GotRequestsReceivedMsg

                    Contacts m ->
                        Contacts.view tokens.contactsTokens m |> Element.map GotContactsMsg

                    Profile m ->
                        Profile.view m |> Element.map GotProfileMsg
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
