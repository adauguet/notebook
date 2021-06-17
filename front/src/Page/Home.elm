module Page.Home exposing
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
import CardDAVHost exposing (CardDAVHost)
import Counters exposing (Counters)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Attribute
        , Device
        , DeviceClass(..)
        , Element
        , alignBottom
        , alignRight
        , alignTop
        , centerX
        , column
        , el
        , fill
        , height
        , mouseOver
        , none
        , padding
        , paddingXY
        , paragraph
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
import Origin exposing (Origin)
import Page.Account as Account
import Page.Card as Card
import Page.Contact as PersonDetails
import Page.Contacts as Contacts
import Page.Directory as Directory
import Page.EditProfile as EditProfile
import Page.Form.Details as FormDetails
import Page.Forms as Forms
import Page.Invites as Invites
import Page.Profile as Profile
import Page.ReceivedRequests as ReceivedRequests
import Page.SentRequests as SentRequests
import Route exposing (link)
import Session exposing (Session(..))
import Tokens exposing (HomeTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UI.Footer as Footer


type alias Model =
    { key : Key
    , host : Host
    , origin : Origin
    , cardDAVHost : CardDAVHost
    , page : Page
    , user : CurrentUser
    , contactsCount : Int
    , sentRequestsCount : Int
    , receivedRequestsCount : Int
    , isMenuVisible : Bool
    }


type Page
    = SentRequests SentRequests.Model
    | ReceivedRequests ReceivedRequests.Model
    | Contacts Contacts.Model
    | Profile Profile.Model
    | PersonDetails PersonDetails.Model
    | Card Card.Model
    | EditProfile EditProfile.Model
    | Directory Directory.Model
    | Account Account.Model
    | Invites Invites.Model
    | Forms Forms.Model
    | FormDetails FormDetails.Model


type Tab
    = TabProfile
    | TabSentRequests
    | TabReceivedRequests
    | TabContacts
    | TabDirectory
    | TabAccount
    | None
    | TabInvites
    | TabForms


tabForPage : Page -> Tab
tabForPage page =
    case page of
        SentRequests _ ->
            TabSentRequests

        ReceivedRequests _ ->
            TabReceivedRequests

        Contacts _ ->
            TabContacts

        Profile _ ->
            TabProfile

        EditProfile _ ->
            TabProfile

        PersonDetails _ ->
            None

        Card _ ->
            None

        Directory _ ->
            TabDirectory

        Account _ ->
            TabAccount

        Invites _ ->
            TabInvites

        Forms _ ->
            TabForms

        FormDetails _ ->
            TabForms


init : Key -> Origin -> Host -> CardDAVHost -> CurrentUser -> Route -> ( Model, Cmd Msg )
init key origin host cardDAVHost user route =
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
                    Profile.init key host cardDAVHost user |> lift Profile GotProfileMsg

                Route.Contact id ->
                    PersonDetails.init host id |> lift PersonDetails GotPersonDetailsMsg

                Route.Card id ->
                    Card.init host id |> lift Card GotCardMsg

                Route.EditProfile ->
                    EditProfile.init key host |> lift EditProfile GotEditProfileMsg

                Route.Directory ->
                    Directory.init host |> lift Directory GotDirectoryMsg

                Route.Account ->
                    Account.init key host |> lift Account GotAccountMsg

                Route.Invites ->
                    ( Invites.init host, Cmd.none ) |> lift Invites GotInvitesMsg

                Route.Forms ->
                    Forms.init origin host |> lift Forms GotFormsMsg

                Route.FormEdit id ->
                    FormDetails.init key origin host id |> lift FormDetails GotFormAnswersMsg
    in
    ( { key = key
      , host = host
      , origin = origin
      , cardDAVHost = cardDAVHost
      , page = page
      , user = user
      , contactsCount = 0
      , sentRequestsCount = 0
      , receivedRequestsCount = 0
      , isMenuVisible = False
      }
    , Cmd.batch [ cmd, Api.getCurrentUserCounters host GotCounters ]
    )


lift : (a -> b) -> (msg -> Msg) -> ( a, Cmd msg ) -> ( b, Cmd Msg )
lift toPage toMsg ( m, cmd ) =
    ( toPage m, Cmd.map toMsg cmd )


type Msg
    = ClickedLogout
    | DidLogout
    | GotSentRequestsMsg SentRequests.Msg
    | GotReceivedRequestsMsg ReceivedRequests.Msg
    | GotContactsMsg Contacts.Msg
    | GotProfileMsg Profile.Msg
    | GotPersonDetailsMsg PersonDetails.Msg
    | GotCardMsg Card.Msg
    | GotEditProfileMsg EditProfile.Msg
    | GotCounters (Result Error Counters)
    | GotDirectoryMsg Directory.Msg
    | ClickedMenu
    | ClickedCloseMenu
    | GotAccountMsg Account.Msg
    | GotInvitesMsg Invites.Msg
    | GotFormsMsg Forms.Msg
    | GotFormAnswersMsg FormDetails.Msg


update : Msg -> Model -> Session -> ( Model, Session, Cmd Msg )
update msg model session =
    case msg of
        ClickedLogout ->
            ( model, session, Api.logout model.host (\_ -> DidLogout) )

        DidLogout ->
            ( model, Out, Route.pushHome model.key Route.Contacts )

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
                    let
                        ( m, cmd ) =
                            ReceivedRequests.update GotReceivedRequestsMsg GotCounters subMsg subModel
                    in
                    ( { model | page = ReceivedRequests m }, session, cmd )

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

        GotPersonDetailsMsg subMsg ->
            case model.page of
                PersonDetails subModel ->
                    let
                        ( m, cmd ) =
                            PersonDetails.update subMsg subModel
                    in
                    ( { model | page = PersonDetails m }, session, cmd )

                _ ->
                    ( model, session, Cmd.none )

        GotCardMsg subMsg ->
            case model.page of
                Card subModel ->
                    Card.update subMsg subModel
                        |> updateWith model session Card GotCardMsg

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
                , sentRequestsCount = counters.sentRequestsCount
                , receivedRequestsCount = counters.receivedRequestsCount
              }
            , session
            , Cmd.none
            )

        GotCounters (Err _) ->
            ( model, session, Cmd.none )

        GotDirectoryMsg subMsg ->
            case model.page of
                Directory subModel ->
                    let
                        ( m, cmd ) =
                            Directory.update GotDirectoryMsg GotCounters subMsg subModel
                    in
                    ( { model | page = Directory m }, session, cmd )

                _ ->
                    ( model, session, Cmd.none )

        ClickedMenu ->
            ( { model | isMenuVisible = True }, session, Cmd.none )

        ClickedCloseMenu ->
            ( { model | isMenuVisible = False }, session, Cmd.none )

        GotAccountMsg subMsg ->
            case model.page of
                Account subModel ->
                    Account.update subMsg subModel
                        |> updateWith model session Account GotAccountMsg

                _ ->
                    ( model, session, Cmd.none )

        GotInvitesMsg subMsg ->
            case model.page of
                Invites subModel ->
                    Invites.update subMsg subModel
                        |> updateWith model session Invites GotInvitesMsg

                _ ->
                    ( model, session, Cmd.none )

        GotFormsMsg subMsg ->
            case model.page of
                Forms subModel ->
                    Forms.update subMsg subModel
                        |> updateWith model session Forms GotFormsMsg

                _ ->
                    ( model, session, Cmd.none )

        GotFormAnswersMsg subMsg ->
            case model.page of
                FormDetails subModel ->
                    FormDetails.update subMsg subModel
                        |> updateWith model session FormDetails GotFormAnswersMsg

                _ ->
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

        origin =
            model.origin

        ( page, cmd ) =
            case route of
                Route.Contacts ->
                    Contacts.init key host |> lift Contacts GotContactsMsg

                Route.SentRequests ->
                    SentRequests.init host |> lift SentRequests GotSentRequestsMsg

                Route.ReceivedRequests ->
                    ReceivedRequests.init host |> lift ReceivedRequests GotReceivedRequestsMsg

                Route.Profile ->
                    Profile.init key host model.cardDAVHost user |> lift Profile GotProfileMsg

                Route.Contact id ->
                    PersonDetails.init host id |> lift PersonDetails GotPersonDetailsMsg

                Route.Card id ->
                    Card.init host id |> lift Card GotCardMsg

                Route.EditProfile ->
                    EditProfile.init key host |> lift EditProfile GotEditProfileMsg

                Route.Directory ->
                    Directory.init host |> lift Directory GotDirectoryMsg

                Route.Account ->
                    Account.init key host |> lift Account GotAccountMsg

                Route.Invites ->
                    ( Invites.init host, Cmd.none ) |> lift Invites GotInvitesMsg

                Route.Forms ->
                    Forms.init origin host |> lift Forms GotFormsMsg

                Route.FormEdit uuid ->
                    FormDetails.init key origin host uuid |> lift FormDetails GotFormAnswersMsg
    in
    ( { model | page = page, isMenuVisible = False }, session, cmd )


updateWith : Model -> Session -> (m -> Page) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Session, Cmd Msg )
updateWith model session toPage toMsg ( m, cmd ) =
    ( { model | page = toPage m }, session, Cmd.map toMsg cmd )


modal : HomeTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.page of
        Account subModel ->
            Account.modal tokens.deleteAccountTokens subModel |> Maybe.map (Element.map GotAccountMsg)

        Forms subModel ->
            Forms.modal subModel.modal |> Maybe.map (Element.map GotFormsMsg)

        FormDetails subModel ->
            FormDetails.modal subModel |> Maybe.map (Element.map GotFormAnswersMsg)

        _ ->
            Nothing


view : Device -> HomeTokens -> Model -> Element Msg
view device tokens model =
    case device.class of
        Phone ->
            phoneView device tokens model

        _ ->
            column
                [ width fill
                , height fill
                , scrollbars
                ]
                [ row [ height fill, width fill ]
                    [ column
                        [ height fill
                        , spacing 16
                        , Background.color Color.gray100
                        ]
                        [ el [ paddingXY 20 36 ] <| UI.logo 22
                        , let
                            separator =
                                el [ width fill, paddingXY 10 10 ] <|
                                    el
                                        [ Border.widthEach { bottom = 0, top = 1, left = 0, right = 0 }
                                        , Border.color Color.gray300
                                        , width fill
                                        ]
                                        none
                          in
                          column [ height fill ]
                            [ let
                                isSelected =
                                    tabForPage model.page == TabProfile
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Profile
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon isSelected "fas fa-address-card"
                                        , text tokens.myInfos
                                        ]
                                }
                            , let
                                isSelected =
                                    tabForPage model.page == TabContacts
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Contacts
                                , label =
                                    row [ spacing 15, width fill ]
                                        [ menuIcon isSelected "fas fa-address-book"
                                        , text tokens.contacts
                                        , case model.contactsCount of
                                            0 ->
                                                none

                                            count ->
                                                el [ paddingXY 10 5, alignRight ] (text <| String.fromInt count)
                                        ]
                                }
                            , separator
                            , let
                                isSelected =
                                    tabForPage model.page == TabDirectory
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Directory
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon isSelected "fas fa-search"
                                        , text "Rechercher"
                                        ]
                                }
                            , let
                                isSelected =
                                    tabForPage model.page == TabSentRequests
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.SentRequests
                                , label =
                                    row [ spacing 15, width fill ]
                                        [ menuIcon isSelected "fas fa-paper-plane"
                                        , text tokens.sentRequest
                                        , case model.sentRequestsCount of
                                            0 ->
                                                none

                                            count ->
                                                el [ alignRight, paddingXY 10 5 ] (text <| String.fromInt count)
                                        ]
                                }
                            , let
                                isSelected =
                                    tabForPage model.page == TabReceivedRequests
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.ReceivedRequests
                                , label =
                                    row [ spacing 15, width fill ]
                                        [ menuIcon isSelected "fas fa-inbox"
                                        , text tokens.receivedRequest
                                        , case model.receivedRequestsCount of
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
                            , separator
                            , let
                                isSelected =
                                    tabForPage model.page == TabForms
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Forms
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon isSelected "fas fa-edit"
                                        , text "Formulaires"
                                        ]
                                }
                            , separator
                            , let
                                isSelected =
                                    tabForPage model.page == TabInvites
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Invites
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon isSelected "fas fa-envelope"
                                        , text "Inviter un proche"
                                        ]
                                }
                            , separator
                            , let
                                isSelected =
                                    tabForPage model.page == TabAccount
                              in
                              link (menuButtonAttributes isSelected)
                                { route = Route.Home Route.Account
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon isSelected "fas fa-user-circle"
                                        , text "Mon compte"
                                        ]
                                }
                            , Input.button
                                (menuButtonAttributes False)
                                { onPress = Just ClickedLogout
                                , label =
                                    row [ spacing 15 ]
                                        [ menuIcon False "fas fa-sign-out-alt"
                                        , text tokens.logOut
                                        ]
                                }
                            ]
                        ]
                    , let
                        headerAttributes =
                            [ width fill, Font.size 32, Font.medium, padding 32 ]
                      in
                      column
                        [ alignTop
                        , width fill
                        , height fill
                        ]
                        (case model.page of
                            SentRequests m ->
                                [ el headerAttributes <| text "Demandes envoyées"
                                , SentRequests.view device tokens.sentRequestsTokens m |> Element.map GotSentRequestsMsg
                                ]

                            ReceivedRequests m ->
                                [ el headerAttributes <| text "Demandes reçues"
                                , ReceivedRequests.view device tokens.receivedRequestsTokens m |> Element.map GotReceivedRequestsMsg
                                ]

                            Contacts m ->
                                [ el headerAttributes <| text "Contacts"
                                , Contacts.view device tokens.contactsTokens m |> Element.map GotContactsMsg
                                ]

                            Profile m ->
                                [ el headerAttributes <| text "Mes coordonnées"
                                , Profile.view device tokens.profileTokens m |> Element.map GotProfileMsg
                                ]

                            PersonDetails m ->
                                [ PersonDetails.view m |> Element.map GotPersonDetailsMsg ]

                            Card m ->
                                [ Card.view m |> Element.map GotCardMsg ]

                            EditProfile m ->
                                [ el headerAttributes <| text "Modifier mes coordonnées"
                                , EditProfile.view device tokens.editProfileTokens m |> Element.map GotEditProfileMsg
                                ]

                            Directory m ->
                                [ el headerAttributes <| text "Rechercher"
                                , Directory.view device m |> Element.map GotDirectoryMsg
                                ]

                            Account _ ->
                                [ el headerAttributes <| text "Mon compte"
                                , Account.view tokens.deleteAccountTokens |> Element.map GotAccountMsg
                                ]

                            Invites m ->
                                [ el headerAttributes <| text "Inviter un proche"
                                , paragraph [ padding 10 ] [ text "Votre contact n'est pas encore inscrit ? Invitez-le à rejoindre CoRépertoire !" ]
                                , Invites.view m |> Element.map GotInvitesMsg
                                ]

                            Forms m ->
                                [ el headerAttributes <| text "Formulaires"
                                , Forms.view tokens.formsTokens m |> Element.map GotFormsMsg
                                ]

                            FormDetails m ->
                                [ el headerAttributes <| text "Formulaire"
                                , FormDetails.view tokens.formAnswerTokens m |> Element.map GotFormAnswersMsg
                                ]
                        )
                    ]
                , Footer.view
                ]


phoneView : Device -> HomeTokens -> Model -> Element Msg
phoneView device tokens model =
    if model.isMenuVisible then
        let
            separator =
                el [ width fill, paddingXY 10 10 ] <|
                    el
                        [ Border.widthEach { bottom = 0, top = 1, left = 0, right = 0 }
                        , Border.color Color.gray300
                        , width fill
                        ]
                        none

            menuAttributes =
                [ paddingXY 20 0
                , height <| px 40
                , Font.color Color.gray600
                , Font.bold
                , Border.roundEach { topLeft = 0, topRight = 100, bottomLeft = 0, bottomRight = 100 }
                , width fill
                ]
        in
        column [ Background.color Color.white, width fill, height fill ]
            [ Input.button [ alignRight, padding 30 ] { onPress = Just ClickedCloseMenu, label = UI.faIcon [] "fas fa-times fa-lg" }
            , link menuAttributes
                { route = Route.Home Route.Profile
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-address-card"
                        , text tokens.myInfos
                        ]
                }
            , link menuAttributes
                { route = Route.Home Route.Contacts
                , label =
                    row [ spacing 15, width fill ]
                        [ menuIcon False "fas fa-address-book"
                        , text tokens.contacts
                        , case model.contactsCount of
                            0 ->
                                none

                            count ->
                                el [ paddingXY 10 5, alignRight ] (text <| String.fromInt count)
                        ]
                }
            , separator
            , link menuAttributes
                { route = Route.Home Route.Directory
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-search"
                        , text "Rechercher"
                        ]
                }
            , link menuAttributes
                { route = Route.Home Route.SentRequests
                , label =
                    row [ spacing 15, width fill ]
                        [ menuIcon False "fas fa-paper-plane"
                        , text tokens.sentRequest
                        , case model.sentRequestsCount of
                            0 ->
                                none

                            count ->
                                el [ alignRight, paddingXY 10 5 ] (text <| String.fromInt count)
                        ]
                }
            , link menuAttributes
                { route = Route.Home Route.ReceivedRequests
                , label =
                    row [ spacing 15, width fill ]
                        [ menuIcon False "fas fa-inbox"
                        , text tokens.receivedRequest
                        , case model.receivedRequestsCount of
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
            , separator
            , link menuAttributes
                { route = Route.Home Route.Forms
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-edit"
                        , text "Formulaires"
                        ]
                }
            , separator
            , link menuAttributes
                { route = Route.Home Route.Invites
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-envelope"
                        , text "Inviter un proche"
                        ]
                }
            , separator
            , link menuAttributes
                { route = Route.Home Route.Account
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-user-circle"
                        , text "Mon compte"
                        ]
                }
            , Input.button menuAttributes
                { onPress = Just ClickedLogout
                , label =
                    row [ spacing 15 ]
                        [ menuIcon False "fas fa-sign-out-alt"
                        , text tokens.logOut
                        ]
                }
            , row [ centerX, paddingXY 0 20, alignBottom ]
                [ link [ centerX, Font.color Color.gray400, Font.size 14 ]
                    { route = Route.Legal
                    , label = text "Mentions légales"
                    }
                , link [ centerX, Font.color Color.gray400, Font.size 14 ]
                    { route = Route.CGU
                    , label = text "CGU"
                    }
                ]
            ]

    else
        column
            [ width fill
            , Background.color Color.gray50
            , height fill
            ]
            [ row [ padding 20, spacing 20 ]
                [ Input.button [] { onPress = Just ClickedMenu, label = UI.faIcon [] "fas fa-bars fa-lg" }
                , UI.logo 22
                ]
            , column [ width fill, height fill, padding 10 ] <|
                case model.page of
                    SentRequests m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Demandes envoyées"
                        , SentRequests.view device tokens.sentRequestsTokens m |> Element.map GotSentRequestsMsg
                        ]

                    ReceivedRequests m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Demandes reçues"
                        , ReceivedRequests.view device tokens.receivedRequestsTokens m |> Element.map GotReceivedRequestsMsg
                        ]

                    Contacts m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Contacts"
                        , Contacts.view device tokens.contactsTokens m |> Element.map GotContactsMsg
                        ]

                    Profile m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Mes coordonnées"
                        , Profile.view device tokens.profileTokens m |> Element.map GotProfileMsg
                        ]

                    PersonDetails m ->
                        [ PersonDetails.view m |> Element.map GotPersonDetailsMsg
                        ]

                    Card m ->
                        [ Card.view m |> Element.map GotCardMsg ]

                    EditProfile m ->
                        [ paragraph [ Font.size 22, Font.heavy, padding 10 ] [ text "Modifier mes coordonnées" ]
                        , EditProfile.view device tokens.editProfileTokens m |> Element.map GotEditProfileMsg
                        ]

                    Directory m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Rechercher"
                        , Directory.view device m |> Element.map GotDirectoryMsg
                        ]

                    Account _ ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Mon compte"
                        , Account.view tokens.deleteAccountTokens |> Element.map GotAccountMsg
                        ]

                    Invites m ->
                        [ paragraph [ Font.size 22, Font.heavy, padding 10 ] [ text "Inviter un proche" ]
                        , paragraph [ padding 10 ] [ text "Votre contact n'est pas encore inscrit ? Inviter-le à rejoindre CoRépertoire !" ]
                        , Invites.view m |> Element.map GotInvitesMsg
                        ]

                    Forms m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Formulaires"
                        , Forms.view tokens.formsTokens m |> Element.map GotFormsMsg
                        ]

                    FormDetails m ->
                        [ el [ Font.size 22, Font.heavy, padding 10 ] <| text "Formulaire"
                        , FormDetails.view tokens.formAnswerTokens m |> Element.map GotFormAnswersMsg
                        ]
            ]


menuButtonAttributes : Bool -> List (Attribute msg)
menuButtonAttributes isSelected =
    if isSelected then
        [ paddingXY 20 0
        , height <| px 40
        , Font.color Color.cr_blue500
        , Font.bold
        , width fill
        ]

    else
        [ paddingXY 20 0
        , height <| px 40
        , Font.color Color.gray600
        , Font.bold
        , width fill
        , mouseOver [ Font.color Color.gray900 ]
        ]


menuIcon : Bool -> String -> Element msg
menuIcon isSelected string =
    if isSelected then
        el [ width <| px 20 ] <| UI.faIcon [ Font.color Color.cr_blue500, centerX ] string

    else
        el [ width <| px 20 ] <| UI.faIcon [ Font.color Color.gray500, centerX ] string
