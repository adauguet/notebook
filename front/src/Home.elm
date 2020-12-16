module Home exposing
    ( Model
    , Msg(..)
    , Page(..)
    , init
    , modal
    , update
    , updateRoute
    , view
    )

import Api
import Browser.Navigation exposing (Key)
import Contacts
import Counters exposing (Counters)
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
        , spaceEvenly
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
import ReceivedInvites
import Route exposing (link)
import Search
import SentInvites
import Session exposing (Session(..))
import Tokens exposing (HomeTokens)
import UI
import UI.Color as Color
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
    , contactsCount : Int
    , sentInvitesCount : Int
    , receivedInvitesCount : Int
    }


type Page
    = SentInvites SentInvites.Model
    | ReceivedInvites ReceivedInvites.Model
    | Contacts Contacts.Model
    | Profile Profile.Model
    | PersonDetails PersonDetails.Model
    | EditProfile EditProfile.Model


type Tab
    = TabProfile
    | TabSentInvites
    | TabReceivedInvites
    | TabContacts
    | None


tabForPage : Page -> Tab
tabForPage page =
    case page of
        SentInvites _ ->
            TabSentInvites

        ReceivedInvites _ ->
            TabReceivedInvites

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

                Route.SentInvites ->
                    SentInvites.init host |> lift SentInvites GotSentInvitesMsg

                Route.ReceivedInvites ->
                    ReceivedInvites.init host |> lift ReceivedInvites GotReceivedInvitesMsg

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
      , contactsCount = 0
      , sentInvitesCount = 0
      , receivedInvitesCount = 0
      }
    , Cmd.batch [ cmd, Api.getCurrentUserCounters host GotCounters ]
    )


lift : (a -> b) -> (msg -> Msg) -> ( a, Cmd msg ) -> ( b, Cmd Msg )
lift toPage toMsg ( m, cmd ) =
    ( toPage m, Cmd.map toMsg cmd )


type Msg
    = ClickedLogout
    | DidLogout (Result Error ())
    | GotSearchMsg Search.Msg
    | GotSentInvitesMsg SentInvites.Msg
    | GotReceivedInvitesMsg ReceivedInvites.Msg
    | GotContactsMsg Contacts.Msg
    | GotProfileMsg Profile.Msg
    | DidInputSearchQuery String
    | ClickedClearQuery
    | GotPersonDetailsMsg PersonDetails.Msg
    | GotEditProfileMsg EditProfile.Msg
    | GotCounters (Result Error Counters)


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

        GotSentInvitesMsg subMsg ->
            case model.page of
                SentInvites subModel ->
                    SentInvites.update subMsg subModel
                        |> updateWith model session SentInvites GotSentInvitesMsg

                _ ->
                    ( model, session, Cmd.none )

        GotReceivedInvitesMsg subMsg ->
            case model.page of
                ReceivedInvites subModel ->
                    ReceivedInvites.update subMsg subModel
                        |> updateWith model session ReceivedInvites GotReceivedInvitesMsg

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

        GotCounters (Ok counters) ->
            ( { model
                | contactsCount = counters.contactsCount
                , sentInvitesCount = counters.sentInvitesCount
                , receivedInvitesCount = counters.receivedInvitesCount
              }
            , session
            , Cmd.none
            )

        GotCounters (Err _) ->
            ( model, session, Cmd.none )


updateRoute : Model -> Session -> Route -> ( Model, Session, Cmd Msg )
updateRoute model session route =
    let
        key =
            model.key

        host =
            model.host

        user =
            model.user

        ( page, cmd ) =
            case route of
                Route.Contacts ->
                    Contacts.init key host |> lift Contacts GotContactsMsg

                Route.SentInvites ->
                    SentInvites.init host |> lift SentInvites GotSentInvitesMsg

                Route.ReceivedInvites ->
                    ReceivedInvites.init host |> lift ReceivedInvites GotReceivedInvitesMsg

                Route.Profile ->
                    Profile.init key host user |> lift Profile GotProfileMsg

                Route.Person id ->
                    PersonDetails.init key host id |> lift PersonDetails GotPersonDetailsMsg

                Route.EditProfile ->
                    EditProfile.init key host |> lift EditProfile GotEditProfileMsg
    in
    ( { model | page = page }, session, cmd )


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
        , Background.color Color.gray50
        ]
        [ row [ spacing 30, padding 10, width fill ]
            [ el [ width <| px 250 ] none
            , Search.view tokens.search model.searchModel |> Element.map GotSearchMsg
            , row [ alignRight, spacing 20 ]
                [ link []
                    { route = Route.Home Route.Profile
                    , label = el [ Font.bold, Font.color Color.gray900 ] <| text tokens.myInfos
                    }
                , Input.button UI.buttonAttributes
                    { onPress = Just ClickedLogout
                    , label = text tokens.logOut
                    }
                ]
            ]
        , row [ spacing 20, height fill, width fill ]
            [ column [ height fill, width <| px 280 ]
                [ link (menuButtonAttributes <| tabForPage model.page == TabContacts)
                    { route = Route.Home Route.Contacts
                    , label =
                        row [ spaceEvenly, width fill ]
                            [ text tokens.contacts
                            , case model.contactsCount of
                                0 ->
                                    none

                                count ->
                                    el [ paddingXY 10 5 ] (text <| String.fromInt count)
                            ]
                    }
                , link (menuButtonAttributes <| tabForPage model.page == TabSentInvites)
                    { route = Route.Home Route.SentInvites
                    , label =
                        row [ spaceEvenly, width fill ]
                            [ text tokens.sentInvite
                            , case model.sentInvitesCount of
                                0 ->
                                    none

                                count ->
                                    el [ paddingXY 10 5 ] (text <| String.fromInt count)
                            ]
                    }
                , link (menuButtonAttributes <| tabForPage model.page == TabReceivedInvites)
                    { route = Route.Home Route.ReceivedInvites
                    , label =
                        row [ spaceEvenly, width fill ]
                            [ text tokens.receivedInvite
                            , case model.receivedInvitesCount of
                                0 ->
                                    none

                                count ->
                                    el
                                        [ Background.color Color.red600
                                        , alignRight
                                        , Font.color Color.white
                                        , paddingXY 10 5
                                        , Border.rounded 100
                                        ]
                                        (text <| String.fromInt count)
                            ]
                    }
                ]
            , column
                [ alignTop
                , width fill
                , paddingEach { top = 20, left = 20, right = 20, bottom = 100 }
                , height fill
                ]
                [ case model.page of
                    SentInvites m ->
                        SentInvites.view tokens.sentInvitesTokens m |> Element.map GotSentInvitesMsg

                    ReceivedInvites m ->
                        ReceivedInvites.view tokens.receivedInvitesTokens m |> Element.map GotReceivedInvitesMsg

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
        [ paddingXY 20 0
        , height <| px 40
        , Font.color Color.gray900
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , Background.color Color.gray200
        ]

    else
        [ paddingXY 20 0
        , height <| px 40
        , Font.color Color.gray900
        , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
        , width fill
        , mouseOver [ Background.color Color.gray100 ]
        ]
