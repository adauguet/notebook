module Page.Profile exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Browser.Navigation exposing (Key)
import CardDAVHost exposing (CardDAVHost)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignRight
        , alignTop
        , centerX
        , centerY
        , clip
        , column
        , el
        , fill
        , height
        , inFront
        , mouseOver
        , none
        , padding
        , paragraph
        , px
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import File exposing (File)
import File.Select as Select
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import List.Extra as List
import PhoneNumber exposing (PhoneNumber)
import Route
import String.Extra as String
import Tokens exposing (ProfileTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UserDetails exposing (UserDetails)


type alias Model =
    { key : Key
    , host : Host
    , cardDAVHost : CardDAVHost
    , mDetails : Maybe UserDetails
    , firstName : String
    , lastName : String
    }


init : Key -> Host -> CardDAVHost -> CurrentUser -> ( Model, Cmd Msg )
init key host cardDAVHost user =
    ( { key = key
      , host = host
      , cardDAVHost = cardDAVHost
      , mDetails = Nothing
      , firstName = user.firstName
      , lastName = user.lastName
      }
    , Api.getCurrentUserDetails host GotUserDetails
    )


type Msg
    = GotUserDetails (Result Error UserDetails)
    | ClickedEdit
    | ClickedEditProfilePicture
    | DidSelectProfilePicture File
    | DidSendProfilePicture (Result Error String)


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotUserDetails (Ok details) ->
            ( { model
                | firstName = details.firstName
                , lastName = details.lastName
                , mDetails = Just details
              }
            , Cmd.none
            )

        GotUserDetails (Err _) ->
            ( model, Cmd.none )

        ClickedEdit ->
            ( model, Route.pushHome model.key Route.EditProfile )

        ClickedEditProfilePicture ->
            ( model, Select.file [ "image/png" ] DidSelectProfilePicture )

        DidSelectProfilePicture file ->
            ( model, Api.uploadProfilePicture model.cardDAVHost file DidSendProfilePicture )

        DidSendProfilePicture (Err _) ->
            ( model, Cmd.none )

        DidSendProfilePicture (Ok url) ->
            let
                _ =
                    Debug.log "url" url

                foo =
                    Maybe.map (\details -> { details | avatarURL = Just url }) model.mDetails
            in
            ( { model | mDetails = foo }, Cmd.none )


view : Device -> ProfileTokens -> Model -> Element Msg
view device tokens model =
    case model.mDetails of
        Just details ->
            detailsView device tokens details

        Nothing ->
            none


detailsView : Device -> ProfileTokens -> UserDetails -> Element Msg
detailsView device tokens details =
    let
        w =
            case ( device.class, device.orientation ) of
                ( Phone, Portrait ) ->
                    fill

                _ ->
                    shrink
    in
    column [ spacing 20, width w ]
        [ column
            [ Border.rounded 10
            , padding 20
            , Background.color Color.white
            , Border.width 1
            , Border.color Color.gray300
            , width fill
            , spacing 40
            ]
            [ profilePictureView details.avatarURL
            , row [ spacing 10 ]
                [ text <| String.toUpper details.lastName
                , text <| String.toTitleCase details.firstName
                ]
            , if UserDetails.isEmpty details then
                text tokens.youDoNotHaveAnyInformation

              else
                column [ spacing 40 ]
                    [ case details.emails of
                        [] ->
                            none

                        emails ->
                            row [ spacing 20 ]
                                [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-at"
                                , column [ spacing 20 ]
                                    (List.map emailView emails)
                                ]
                    , case details.phoneNumbers of
                        [] ->
                            none

                        phoneNumbers ->
                            row [ spacing 20 ]
                                [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
                                , column [ spacing 20 ]
                                    (List.map phoneNumberView phoneNumbers)
                                ]
                    , case details.addresses of
                        [] ->
                            none

                        addresses ->
                            row [ spacing 20, width fill ]
                                [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "far fa-envelope"
                                , column [ spacing 20, width fill ]
                                    (List.map addressView addresses)
                                ]
                    ]
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedEdit
                , label = text tokens.editMyAccount
                }
            ]
        ]


profilePictureView : Maybe String -> Element Msg
profilePictureView mAvatarURL =
    case mAvatarURL of
        Just url ->
            el
                [ padding 4
                , inFront <|
                    Input.button [ alignRight ]
                        { label =
                            el
                                [ Border.rounded 1000
                                , clip
                                , Background.color Color.cr_blue500
                                , UI.shadowLg
                                , mouseOver
                                    [ Background.color Color.cr_blue550
                                    ]
                                ]
                            <|
                                UI.faIcon [ padding 8, Font.size 12, Font.color Color.white ] "fas fa-pen"
                        , onPress = Just ClickedEditProfilePicture
                        }
                ]
            <|
                el
                    [ width <| px 100
                    , height <| px 100
                    , Border.rounded 1000
                    , clip
                    , Background.image url
                    ]
                    none

        Nothing ->
            el
                [ width <| px 100
                , height <| px 100
                , clip
                , Border.rounded 1000
                , clip
                , Background.color Color.gray200
                ]
            <|
                UI.faIcon
                    [ Font.size 55
                    , Font.color Color.white
                    , centerX
                    , centerY
                    ]
                    "fas fa-user"


emailView : Email -> Element msg
emailView email =
    UI.mailTo [ Font.color Color.cr_blue500, width fill, height fill ]
        { email = email
        , label = text <| Email.raw email
        }


phoneNumberView : PhoneNumber -> Element msg
phoneNumberView phoneNumber =
    UI.call [ Font.color Color.cr_blue500 ]
        { phoneNumber = phoneNumber
        , label = text <| PhoneNumber.format phoneNumber
        }


addressView : Address -> Element msg
addressView address =
    column [ spacing 10, width fill ]
        [ paragraph [ width fill ] [ text address.street ]
        , if String.isEmpty address.streetLine2 then
            none

          else
            text address.streetLine2
        , paragraph [ spacing 5 ]
            [ text address.postalCode
            , text " "
            , text address.city
            ]
        , text address.country
        ]
