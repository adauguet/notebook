module Page.Profile exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Browser.Navigation exposing (Key)
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignTop
        , column
        , fill
        , height
        , none
        , padding
        , paragraph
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
    , mDetails : Maybe UserDetails
    , firstName : String
    , lastName : String
    }


init : Key -> Host -> CurrentUser -> ( Model, Cmd Msg )
init key host user =
    ( { key = key
      , host = host
      , mDetails = Nothing
      , firstName = user.firstName
      , lastName = user.lastName
      }
    , Api.getCurrentUserDetails host GotUserDetails
    )


type Msg
    = GotUserDetails (Result Error UserDetails)
    | ClickedEdit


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


view : Device -> ProfileTokens -> Model -> Element Msg
view device tokens model =
    case model.mDetails of
        Just details ->
            detailsView device tokens details

        Nothing ->
            none


detailsView : Device -> ProfileTokens -> UserDetails -> Element Msg
detailsView device tokens details =
    case ( device.class, device.orientation ) of
        ( Phone, Portrait ) ->
            column [ spacing 20, width fill ]
                [ column
                    [ Border.rounded 10
                    , padding 20
                    , Background.color Color.white
                    , Border.width 1
                    , Border.color Color.gray300
                    , width fill
                    , spacing 40
                    ]
                    [ row [ spacing 10 ]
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

        _ ->
            column [ spacing 20, width shrink ]
                [ column
                    [ Border.rounded 10
                    , padding 20
                    , Background.color Color.white
                    , Border.width 1
                    , Border.color Color.gray300
                    , width fill
                    , spacing 40
                    ]
                    [ row [ spacing 10 ]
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
