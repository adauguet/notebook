module Page.Contacts exposing (Model, Msg, init, update, view)

import Address
import Api
import Browser.Navigation exposing (Key)
import Contact exposing (Contact)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignRight
        , centerX
        , centerY
        , clip
        , clipX
        , el
        , fill
        , height
        , indexedTable
        , minimum
        , none
        , paddingXY
        , pointer
        , px
        , row
        , shrink
        , spacing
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
    , contacts : List Contact
    , currentIndex : Int
    }


init : Key -> Host -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , contacts = []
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
            ( { model | contacts = contacts }, Cmd.none )

        GotContacts (Err _) ->
            ( model, Cmd.none )

        DidEnterRow index ->
            ( { model | currentIndex = index }, Cmd.none )

        DidLeaveRow ->
            ( { model | currentIndex = -1 }, Cmd.none )


view : Device -> ContactsTokens -> Model -> Element Msg
view device tokens model =
    case model.contacts of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noContacts

        contacts ->
            indexedTable
                [ width fill
                , Border.rounded 10
                , Background.color Color.white
                , Border.width 1
                , Border.color Color.gray300
                , paddingXY 0 20
                , height fill
                , clipX
                ]
                { data = contacts
                , columns =
                    let
                        formatMore list =
                            "(+" ++ String.fromInt (List.length list) ++ ")"

                        profilePictureColumn =
                            { header = none
                            , width = fill
                            , view =
                                \index contact ->
                                    cell contact model.currentIndex index <|
                                        case contact.avatarURL of
                                            Just url ->
                                                el
                                                    [ width <| px 38
                                                    , height <| px 38
                                                    , Border.rounded 1000
                                                    , clip
                                                    , Background.image url
                                                    ]
                                                    none

                                            Nothing ->
                                                el [ width <| px 38, height <| px 38, clip, Border.rounded 1000, clip, Background.color Color.gray200 ] <|
                                                    UI.faIcon [ Font.size 20, Font.color Color.white, centerX, centerY ] "fas fa-user"
                            }

                        nameColumn =
                            { header = UI.header tokens.name
                            , width = fill
                            , view =
                                \index contact ->
                                    cell contact model.currentIndex index <|
                                        row [ spacing 10 ]
                                            [ text <| String.toUpper contact.lastName
                                            , text <| String.toTitleCase <| String.toLower contact.firstName
                                            ]
                            }

                        emailColumn =
                            { header = UI.header tokens.email
                            , width = shrink |> minimum 150
                            , view =
                                \index contact ->
                                    let
                                        content =
                                            case contact.emails of
                                                [] ->
                                                    none

                                                [ email ] ->
                                                    el [ width fill, clip ] <| text <| Email.raw email

                                                x :: xs ->
                                                    row [ width fill, clip, spacing 5 ]
                                                        [ text <| Email.raw x
                                                        , el [ alignRight, Font.color Color.gray400 ] <| text <| formatMore xs
                                                        ]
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
                                            case contact.phoneNumbers of
                                                [] ->
                                                    none

                                                [ phoneNumber ] ->
                                                    el [ width fill, clip ] <| text <| PhoneNumber.format phoneNumber

                                                x :: xs ->
                                                    row [ width fill, clip, spacing 5 ]
                                                        [ text <| PhoneNumber.format x
                                                        , el [ alignRight, Font.color Color.gray400 ] <| text <| formatMore xs
                                                        ]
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
                                            case contact.addresses of
                                                [] ->
                                                    none

                                                [ address ] ->
                                                    el [ width fill, clip ] <| text <| Address.format address

                                                x :: xs ->
                                                    row [ width fill, clip, spacing 5 ]
                                                        [ text <| Address.format x
                                                        , el [ alignRight, Font.color Color.gray400 ] <| text <| formatMore xs
                                                        ]
                                    in
                                    cell contact model.currentIndex index content
                            }
                    in
                    case ( device.class, device.orientation ) of
                        ( Phone, Portrait ) ->
                            [ nameColumn ]

                        ( Phone, Landscape ) ->
                            [ nameColumn, emailColumn, phoneNumberColumn ]

                        ( Tablet, Portrait ) ->
                            [ nameColumn, emailColumn ]

                        ( Tablet, Landscape ) ->
                            [ nameColumn, emailColumn, phoneNumberColumn ]

                        _ ->
                            [ profilePictureColumn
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
        , paddingXY 20 0
        , width fill
        ]
        { route = Route.Home <| Route.Person contact.id
        , label = el [ centerY, width fill ] <| content
        }
