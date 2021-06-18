module Page.Contacts exposing (Model, Msg, init, update, view)

import Address
import Api
import Browser.Navigation exposing (Key)
import Contact exposing (Contact(..))
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , centerY
        , clip
        , clipX
        , el
        , fill
        , height
        , indexedTable
        , minimum
        , none
        , padding
        , paddingEach
        , paddingXY
        , pointer
        , px
        , shrink
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Events exposing (onMouseEnter, onMouseLeave)
import Element.Font as Font
import Email
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import PhoneNumber
import Route
import String.Extra as String
import Tokens exposing (ContactsTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    , contacts : Maybe (List Contact)
    , currentIndex : Int
    }


init : Key -> Host -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , contacts = Nothing
      , currentIndex = -1
      }
    , Api.getContacts host GotContacts
    )


type Msg
    = GotContacts (Result Error (List Contact))
    | DidEnterRow Int
    | DidLeaveRow


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotContacts (Ok contacts) ->
            ( { model | contacts = Just contacts }, Cmd.none )

        GotContacts (Err _) ->
            ( model, Cmd.none )

        DidEnterRow index ->
            ( { model | currentIndex = index }, Cmd.none )

        DidLeaveRow ->
            ( { model | currentIndex = -1 }, Cmd.none )


view : Device -> ContactsTokens -> Model -> Element Msg
view device tokens model =
    case model.contacts of
        Nothing ->
            el [ padding 32, Font.color Color.gray500 ] <| text "Chargement ..."

        Just [] ->
            el [ padding 32, Font.color Color.gray500 ] <| text tokens.noContacts

        Just contacts ->
            indexedTable
                [ width fill
                , Border.rounded 10
                , Background.color Color.white
                , paddingEach { top = 8, left = 0, right = 8, bottom = 8 }
                , height fill
                , clipX
                ]
                { data = contacts
                , columns =
                    let
                        syncedColumn =
                            { header = none
                            , width = shrink
                            , view =
                                \_ contact ->
                                    el [ paddingEach { left = 5, top = 5, bottom = 5, right = 0 }, height fill ] <|
                                        el
                                            [ width <| px 5
                                            , height fill
                                            , Background.color <|
                                                case contact of
                                                    ContactUser_ _ ->
                                                        Color.cr_blue500

                                                    ContactCard _ ->
                                                        Color.gray200
                                            , Border.rounded 10
                                            ]
                                            none
                            }

                        profilePictureColumn =
                            { header = none
                            , width = shrink
                            , view =
                                \index contact ->
                                    cell contact model.currentIndex index <|
                                        case contact of
                                            ContactUser_ user ->
                                                UI.imageURL user.avatarURL 36

                                            ContactCard card ->
                                                UI.imageURL card.imageURL 36
                            }

                        nameColumn =
                            { header = UI.header tokens.name
                            , width = shrink
                            , view =
                                \index contact ->
                                    case contact of
                                        ContactUser_ user ->
                                            cell contact model.currentIndex index <|
                                                el [ Font.bold ] <|
                                                    text <|
                                                        String.join " "
                                                            [ String.toUpper user.familyName
                                                            , String.toTitleCase <| String.toLower user.givenName
                                                            ]

                                        ContactCard card ->
                                            cell contact model.currentIndex index <|
                                                el [ Font.bold ] <|
                                                    text <|
                                                        String.join " "
                                                            [ String.toUpper card.familyName
                                                            , String.toTitleCase <| String.toLower card.givenName
                                                            ]
                            }

                        emailColumn =
                            { header = UI.header tokens.email
                            , width = shrink |> minimum 150
                            , view =
                                \index contact ->
                                    let
                                        content =
                                            case contact of
                                                ContactUser_ user ->
                                                    case user.emails of
                                                        [] ->
                                                            none

                                                        [ email ] ->
                                                            el [ width fill, clip ] <| text <| Email.raw email

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| Email.raw x

                                                ContactCard card ->
                                                    case card.emails of
                                                        [] ->
                                                            none

                                                        [ email ] ->
                                                            el [ width fill, clip ] <| text <| Email.raw email

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| Email.raw x
                                    in
                                    cell contact model.currentIndex index content
                            }

                        phoneNumberColumn =
                            { header = UI.header tokens.phoneNumber
                            , width = shrink |> minimum 150
                            , view =
                                \index contact ->
                                    let
                                        content =
                                            case contact of
                                                ContactUser_ user ->
                                                    case user.phoneNumbers of
                                                        [] ->
                                                            none

                                                        [ phoneNumber ] ->
                                                            el [ width fill, clip ] <| text <| PhoneNumber.format phoneNumber

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| PhoneNumber.format x

                                                ContactCard card ->
                                                    case card.phoneNumbers of
                                                        [] ->
                                                            none

                                                        [ phoneNumber ] ->
                                                            el [ width fill, clip ] <| text <| PhoneNumber.format phoneNumber

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| PhoneNumber.format x
                                    in
                                    cell contact model.currentIndex index content
                            }

                        addressColumn =
                            { header = UI.header tokens.address
                            , width = shrink |> minimum 150
                            , view =
                                \index contact ->
                                    let
                                        content =
                                            case contact of
                                                ContactUser_ user ->
                                                    case user.addresses of
                                                        [] ->
                                                            none

                                                        [ address ] ->
                                                            el [ width fill, clip ] <| text <| Address.format address

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| Address.format x

                                                ContactCard card ->
                                                    case card.addresses of
                                                        [] ->
                                                            none

                                                        [ address ] ->
                                                            el [ width fill, clip ] <| text <| Address.format address

                                                        x :: _ ->
                                                            el [ width fill, clip ] <| text <| Address.format x
                                    in
                                    cell contact model.currentIndex index content
                            }
                    in
                    case ( device.class, device.orientation ) of
                        ( Phone, Portrait ) ->
                            [ syncedColumn, nameColumn ]

                        ( Phone, Landscape ) ->
                            [ syncedColumn, nameColumn, emailColumn, phoneNumberColumn ]

                        ( Tablet, Portrait ) ->
                            [ syncedColumn, nameColumn, emailColumn ]

                        ( Tablet, Landscape ) ->
                            [ syncedColumn, nameColumn, emailColumn, phoneNumberColumn ]

                        _ ->
                            [ syncedColumn
                            , profilePictureColumn
                            , nameColumn
                            , emailColumn
                            , phoneNumberColumn
                            , addressColumn
                            ]
                }


cell : Contact -> Int -> Int -> Element Msg -> Element Msg
cell contact currentIndex index content =
    Route.link
        [ height <| px 40
        , pointer
        , onMouseEnter <| DidEnterRow index
        , onMouseLeave DidLeaveRow
        , Background.color
            (if currentIndex == index then
                Color.gray100

             else
                Color.white
            )
        , paddingXY 10 0
        , width fill
        ]
        { route =
            case contact of
                ContactUser_ user ->
                    Route.Home <| Route.Contact user.id

                ContactCard card ->
                    Route.Home <| Route.Card card.id
        , label = el [ centerY, width fill ] content
        }
