module Home exposing (Model, Msg(..), Page(..), init, modal, update, view)

import Api
import Auth
import Browser.Navigation exposing (Key)
import Contacts
import CurrentUser exposing (CurrentUser)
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
        , mouseOver
        , none
        , padding
        , paddingXY
        , px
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
import UI.Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , page : Page
    , email : String
    , password : String
    , user : CurrentUser
    , query : String
    , searchModel : Search.Model
    }


type Page
    = RequestsSent RequestsSent.Model
    | RequestsReceived RequestsReceived.Model
    | Contacts Contacts.Model
    | Profile Profile.Model


type Tab
    = TabRequestsSent
    | TabRequestReceived
    | TabContacts
    | None


tabForPage : Page -> Tab
tabForPage page =
    case page of
        RequestsSent _ ->
            TabRequestsSent

        RequestsReceived _ ->
            TabRequestReceived

        Contacts _ ->
            TabContacts

        Profile _ ->
            None


init : Key -> Host -> CurrentUser -> Route -> ( Model, Cmd Msg )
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

        ( searchModel, searchCmd ) =
            Search.init host
    in
    ( { key = key
      , host = host
      , page = page
      , email = ""
      , password = ""
      , user = user
      , query = ""
      , searchModel = searchModel
      }
    , Cmd.batch [ cmd, Cmd.map GotSearchMsg searchCmd ]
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
    | GotSearchMsg Search.Msg
    | ClickedRequestsSent
    | GotRequestsSentMsg RequestsSent.Msg
    | ClickedRequestsReceived
    | GotRequestsReceivedMsg RequestsReceived.Msg
    | ClickedContacts
    | GotContactsMsg Contacts.Msg
    | GotProfileMsg Profile.Msg
    | DidInputSearchQuery String
    | ClickedClearQuery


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

        GotSearchMsg subMsg ->
            let
                ( searchModel, searchCmd ) =
                    Search.update subMsg model.searchModel
            in
            ( { model | searchModel = searchModel }, session, Cmd.map GotSearchMsg searchCmd )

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

        DidInputSearchQuery string ->
            ( { model | query = string }, session, Cmd.none )

        ClickedClearQuery ->
            ( { model | query = "" }, session, Cmd.none )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


modal : HomeTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    let
        searchModal =
            Search.modal model.searchModel
    in
    case searchModal of
        Just searchModal_ ->
            Just <| Element.map GotSearchMsg <| searchModal_

        Nothing ->
            case model.page of
                Profile subModel ->
                    Profile.modal tokens.deleteAccountTokens subModel |> Maybe.map (Element.map GotProfileMsg)

                Contacts subModel ->
                    Contacts.modal tokens.contactDetailsTokens subModel |> Maybe.map (Element.map GotContactsMsg)

                _ ->
                    Nothing


view : HomeTokens -> Model -> Element Msg
view tokens model =
    column
        [ width fill
        , height fill
        , spacing 20
        , Background.color UI.Color.white
        ]
        [ row [ spacing 30, padding 10, width fill ]
            [ el [ width <| px 250 ] none
            , Search.view tokens.search model.searchModel |> Element.map GotSearchMsg
            , link [ alignRight ]
                { route = Route.Home Route.Profile
                , label = text tokens.profile
                }
            , el [ alignRight ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just ClickedLogout
                    , label = text tokens.logOut
                    }
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ spacing 5, height fill, width <| px 250 ]
                [ Input.button (menuButtonAttributes <| tabForPage model.page == TabContacts)
                    { onPress = Just ClickedContacts
                    , label = text tokens.contacts
                    }
                , Input.button (menuButtonAttributes <| tabForPage model.page == TabRequestsSent)
                    { onPress = Just ClickedRequestsSent
                    , label = text tokens.requestSent
                    }
                , Input.button (menuButtonAttributes <| tabForPage model.page == TabRequestReceived)
                    { onPress = Just ClickedRequestsReceived
                    , label = text tokens.requestReceived
                    }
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
                        Profile.view tokens.profileTokens m |> Element.map GotProfileMsg
                ]
            ]
        ]


menuButtonAttributes : Bool -> List (Attribute msg)
menuButtonAttributes isSelected =
    if isSelected then
        [ paddingXY 30 15
        , Font.color Color.gray900
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , Background.color Color.gray200
        ]

    else
        [ paddingXY 30 15
        , Font.color Color.gray900
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , mouseOver [ Background.color Color.gray100 ]
        ]
