module Home exposing
    ( Model
    , Msg(..)
    , Page(..)
    , init
    , modal
    , subscriptions
    , update
    , view
    )

import Api
import Browser.Navigation exposing (Key)
import Contacts
import CurrentUser exposing (CurrentUser)
import EditProfile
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
        , paddingEach
        , paddingXY
        , px
        , row
        , scrollbars
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Home.Route as Route exposing (Route(..))
import Host exposing (Host)
import Http exposing (Error)
import PersonDetails
import Profile
import ReceivedRequests
import Route exposing (link)
import Search
import SentRequests
import Session exposing (Session(..))
import Tokens exposing (HomeTokens)
import UI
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
    = SentRequests SentRequests.Model
    | ReceivedRequests ReceivedRequests.Model
    | Contacts Contacts.Model
    | Profile Profile.Model
    | PersonDetails PersonDetails.Model
    | EditProfile EditProfile.Model


type Tab
    = TabProfile
    | TabSentRequests
    | TabReceivedRequest
    | TabContacts
    | None


tabForPage : Page -> Tab
tabForPage page =
    case page of
        SentRequests _ ->
            TabSentRequests

        ReceivedRequests _ ->
            TabReceivedRequest

        Contacts _ ->
            TabContacts

        Profile _ ->
            TabProfile

        EditProfile _ ->
            TabProfile

        PersonDetails _ ->
            None


init : Key -> Host -> CurrentUser -> Route -> ( Model, Cmd Msg )
init key host user route =
    let
        ( page, cmd ) =
            case route of
                Route.Contacts ->
                    Contacts.init key host |> lift Contacts GotContactsMsg

                Route.SentRequests ->
                    SentRequests.init host |> lift SentRequests GotSentRequestsMsg

                Route.ReceivedRequests ->
                    ReceivedRequests.init host |> lift ReceivedRequests GotReceivedRequestsMsg

                Route.Profile ->
                    Profile.init key host user |> lift Profile GotProfileMsg

                Route.Person id ->
                    PersonDetails.init key host id |> lift PersonDetails GotPersonDetailsMsg

                Route.EditProfile ->
                    EditProfile.init key host |> lift EditProfile GotEditProfileMsg
    in
    ( { key = key
      , host = host
      , page = page
      , email = ""
      , password = ""
      , user = user
      , query = ""
      , searchModel = Search.init key host
      }
    , cmd
    )


lift : (a -> b) -> (msg -> Msg) -> ( a, Cmd msg ) -> ( b, Cmd Msg )
lift toPage toMsg ( m, cmd ) =
    ( toPage m, Cmd.map toMsg cmd )


type Msg
    = ClickedLogout
    | DidLogout (Result Error ())
    | GotSearchMsg Search.Msg
    | GotSentRequestsMsg SentRequests.Msg
    | GotReceivedRequestsMsg ReceivedRequests.Msg
    | GotContactsMsg Contacts.Msg
    | GotProfileMsg Profile.Msg
    | DidInputSearchQuery String
    | ClickedClearQuery
    | GotPersonDetailsMsg PersonDetails.Msg
    | GotEditProfileMsg EditProfile.Msg


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host DidLogout )

        DidLogout _ ->
            ( model, Out, Route.pushHome model.key Route.Contacts )

        GotSearchMsg subMsg ->
            let
                ( searchModel, searchCmd ) =
                    Search.update subMsg model.searchModel
            in
            ( { model | searchModel = searchModel }, session, Cmd.map GotSearchMsg searchCmd )

        GotSentRequestsMsg subMsg ->
            case model.page of
                SentRequests subModel ->
                    SentRequests.update subMsg subModel
                        |> updateWith model session SentRequests GotSentRequestsMsg

                _ ->
                    ( model, session, Cmd.none )

        GotReceivedRequestsMsg subMsg ->
            case model.page of
                ReceivedRequests subModel ->
                    ReceivedRequests.update subMsg subModel
                        |> updateWith model session ReceivedRequests GotReceivedRequestsMsg

                _ ->
                    ( model, session, Cmd.none )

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

        GotPersonDetailsMsg subMsg ->
            case model.page of
                PersonDetails subModel ->
                    PersonDetails.update subMsg subModel
                        |> updateWith model session PersonDetails GotPersonDetailsMsg

                _ ->
                    ( model, session, Cmd.none )

        GotEditProfileMsg subMsg ->
            case model.page of
                EditProfile subModel ->
                    EditProfile.update subMsg subModel
                        |> updateWith model session EditProfile GotEditProfileMsg

                _ ->
                    ( model, session, Cmd.none )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


modal : HomeTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.page of
        Profile subModel ->
            Profile.modal tokens.deleteAccountTokens subModel |> Maybe.map (Element.map GotProfileMsg)

        _ ->
            Nothing


view : HomeTokens -> Model -> Element Msg
view tokens model =
    column
        [ width fill
        , height fill
        , spacing 20
        , scrollbars
        , Background.color Color.gray100
        ]
        [ row [ spacing 30, padding 10, width fill ]
            [ el [ width <| px 250 ] none
            , Search.view tokens.search model.searchModel |> Element.map GotSearchMsg
            , el [ alignRight ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just ClickedLogout
                    , label = text tokens.logOut
                    }
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ height fill, width <| px 250 ]
                [ el
                    [ paddingXY 30 15
                    , Font.color Color.gray900
                    , Font.bold
                    , width fill
                    ]
                    (text <| model.user.firstName ++ " " ++ model.user.lastName)
                , link (menuButtonAttributes <| tabForPage model.page == TabProfile)
                    { route = Route.Home Route.Profile
                    , label = text tokens.profile
                    }
                , link (menuButtonAttributes <| tabForPage model.page == TabContacts)
                    { route = Route.Home Route.Contacts
                    , label = text tokens.contacts
                    }
                , link (menuButtonAttributes <| tabForPage model.page == TabSentRequests)
                    { route = Route.Home Route.SentRequests
                    , label = text tokens.sentRequest
                    }
                , link (menuButtonAttributes <| tabForPage model.page == TabReceivedRequest)
                    { route = Route.Home Route.ReceivedRequests
                    , label = text tokens.receivedRequest
                    }
                ]
            , column
                [ alignTop
                , width fill
                , paddingEach { top = 20, left = 20, right = 20, bottom = 100 }
                , height fill
                ]
                [ case model.page of
                    SentRequests m ->
                        SentRequests.view tokens.sentRequestsTokens m |> Element.map GotSentRequestsMsg

                    ReceivedRequests m ->
                        ReceivedRequests.view tokens.receivedRequestsTokens m |> Element.map GotReceivedRequestsMsg

                    Contacts m ->
                        Contacts.view tokens.contactsTokens m |> Element.map GotContactsMsg

                    Profile m ->
                        Profile.view tokens.profileTokens m |> Element.map GotProfileMsg

                    PersonDetails m ->
                        PersonDetails.view tokens.personDetailsTokens m |> Element.map GotPersonDetailsMsg

                    EditProfile m ->
                        EditProfile.view tokens.editProfileTokens m |> Element.map GotEditProfileMsg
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


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.page of
        Profile m ->
            Profile.subscriptions m |> Sub.map GotProfileMsg

        _ ->
            Sub.none
