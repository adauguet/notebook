module Page.EditProfile exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Attribute
        , Device
        , DeviceClass(..)
        , Element
        , Orientation(..)
        , alignRight
        , alignTop
        , centerX
        , centerY
        , clipX
        , column
        , el
        , fill
        , height
        , minimum
        , none
        , padding
        , px
        , row
        , shrink
        , spacing
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Extra exposing (transparent)
import Element.Font as Font
import Element.Input as Input
import Email
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import List.Extra as List
import NonEmpty exposing (NonEmpty)
import PhoneNumber
import Route
import Tokens exposing (EditProfileTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UserDetails exposing (UserDetails)


type alias Model =
    { key : Key
    , host : Host
    , firstName : String
    , lastName : String
    , emails : NonEmpty String
    , phoneNumbers : NonEmpty String
    , addresses : NonEmpty Address
    , state : State
    }


type State
    = Default
    | Error (List UserDetails.Error)


init : Key -> Host -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , firstName = ""
      , lastName = ""
      , emails = NonEmpty.fromElement ""
      , phoneNumbers = NonEmpty.fromElement ""
      , addresses = NonEmpty.fromElement Address.blank
      , state = Default
      }
    , Api.getCurrentUserDetails host GotUserDetails
    )


type Msg
    = GotUserDetails (Result Error UserDetails)
    | DidInputFirstName String
    | DidInputLastName String
    | DidInputEmail Int String
    | DidInputPhoneNumber Int String
    | ClickedCancel
    | ClickedSaveChanges
    | DidUpdateUserDetails (Result Error ())
    | ClickedDeleteEmail Int
    | ClickedAddEmail
    | ClickedDeletePhoneNumber Int
    | ClickedAddPhoneNumber
    | DidInputStreet Int Address String
    | DidInputStreetLine2 Int Address String
    | DidInputPostalCode Int Address String
    | DidInputCity Int Address String
    | DidInputCountry Int Address String
    | ClickedAddAddress
    | ClickedDeleteAddress Int


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotUserDetails (Ok details) ->
            ( { model
                | firstName = details.firstName
                , lastName = details.lastName
                , emails =
                    details.emails
                        |> List.map Email.raw
                        |> NonEmpty.fromList
                        |> NonEmpty.withDefault ""
                , phoneNumbers =
                    details.phoneNumbers
                        |> List.map PhoneNumber.raw
                        |> NonEmpty.fromList
                        |> NonEmpty.withDefault ""
                , addresses =
                    details.addresses
                        |> NonEmpty.fromList
                        |> NonEmpty.withDefault Address.blank
              }
            , Cmd.none
            )

        GotUserDetails (Err _) ->
            ( model, Cmd.none )

        DidInputFirstName firstName ->
            ( { model | firstName = firstName }, Cmd.none )

        DidInputLastName lastName ->
            ( { model | lastName = lastName }, Cmd.none )

        DidInputEmail index email ->
            ( { model | emails = NonEmpty.setAt index email model.emails }, Cmd.none )

        DidInputPhoneNumber index phoneNumber ->
            ( { model | phoneNumbers = NonEmpty.setAt index phoneNumber model.phoneNumbers }, Cmd.none )

        ClickedCancel ->
            ( model, Route.pushHome model.key Route.Profile )

        ClickedSaveChanges ->
            case
                UserDetails.make model.firstName
                    model.lastName
                    (NonEmpty.toList model.emails)
                    (NonEmpty.toList model.phoneNumbers)
                    (NonEmpty.toList model.addresses)
            of
                Ok details ->
                    ( model, Api.putCurrentUserDetails model.host details DidUpdateUserDetails )

                Err errors ->
                    ( { model | state = Error errors }, Cmd.none )

        DidUpdateUserDetails (Ok _) ->
            ( model, Route.pushHome model.key Route.Profile )

        DidUpdateUserDetails (Err _) ->
            ( model, Cmd.none )

        ClickedDeleteEmail index ->
            ( { model
                | emails =
                    model.emails
                        |> NonEmpty.removeAt index
                        |> NonEmpty.withDefault ""
              }
            , Cmd.none
            )

        ClickedAddEmail ->
            ( { model | emails = NonEmpty.add "" model.emails }, Cmd.none )

        ClickedDeletePhoneNumber index ->
            ( { model
                | phoneNumbers =
                    model.phoneNumbers
                        |> NonEmpty.removeAt index
                        |> NonEmpty.withDefault ""
              }
            , Cmd.none
            )

        ClickedAddPhoneNumber ->
            ( { model | phoneNumbers = NonEmpty.add "" model.phoneNumbers }, Cmd.none )

        DidInputStreet index address street ->
            ( { model | addresses = NonEmpty.setAt index { address | street = street } model.addresses }, Cmd.none )

        DidInputStreetLine2 index address streetLine2 ->
            ( { model | addresses = NonEmpty.setAt index { address | streetLine2 = streetLine2 } model.addresses }, Cmd.none )

        DidInputPostalCode index address postalCode ->
            ( { model | addresses = NonEmpty.setAt index { address | postalCode = postalCode } model.addresses }, Cmd.none )

        DidInputCity index address city ->
            ( { model | addresses = NonEmpty.setAt index { address | city = city } model.addresses }, Cmd.none )

        DidInputCountry index address country ->
            ( { model | addresses = NonEmpty.setAt index { address | country = country } model.addresses }, Cmd.none )

        ClickedAddAddress ->
            ( { model | addresses = NonEmpty.add Address.blank model.addresses }, Cmd.none )

        ClickedDeleteAddress index ->
            ( { model
                | addresses =
                    model.addresses
                        |> NonEmpty.removeAt index
                        |> NonEmpty.withDefault Address.blank
              }
            , Cmd.none
            )


rightColumnWidth : Int
rightColumnWidth =
    40


view : Device -> EditProfileTokens -> Model -> Element Msg
view device tokens model =
    case ( device.class, device.orientation ) of
        ( Phone, Portrait ) ->
            column
                [ Border.rounded 10
                , Border.width 1
                , Border.color Color.gray300
                , Background.color Color.white
                , padding 20
                , spacing 40
                , width fill
                ]
                [ row [ width fill, spacing 30 ]
                    [ el [ width <| px 0 ] none
                    , row [ width fill, spacing 10 ]
                        [ wrappedRow [ width fill, spacing 10 ]
                            [ Input.text [ width <| minimum 150 <| fill ]
                                { onChange = DidInputFirstName
                                , text = model.firstName
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.firstName
                                }
                            , Input.text [ width <| minimum 150 <| fill ]
                                { onChange = DidInputLastName
                                , text = model.lastName
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.lastName
                                }
                            ]
                        , el [ width <| px rightColumnWidth ] none
                        ]
                    ]
                , emailsView tokens model.emails
                , phoneNumbersView tokens model.phoneNumbers
                , addressesView tokens model.addresses
                , row [ width fill, spacing 10 ]
                    [ el [ width fill ] <|
                        row [ alignRight, spacing 5 ]
                            [ Input.button UI.textButtonAttributes
                                { onPress = Just ClickedCancel
                                , label = text tokens.cancel
                                }
                            , Input.button UI.buttonAttributes
                                { onPress = Just ClickedSaveChanges
                                , label = text tokens.save
                                }
                            ]
                    , el [ width <| px rightColumnWidth ] none
                    ]
                ]

        _ ->
            column
                [ Border.rounded 10
                , Border.width 1
                , Border.color Color.gray300
                , Background.color Color.white
                , padding 20
                , spacing 40
                , width shrink
                ]
                [ row [ width fill, spacing 30 ]
                    [ el [ width <| px 0 ] none
                    , row [ width fill, spacing 10 ]
                        [ wrappedRow [ width fill, spacing 10 ]
                            [ Input.text [ width <| minimum 150 <| fill ]
                                { onChange = DidInputFirstName
                                , text = model.firstName
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.firstName
                                }
                            , Input.text [ width <| minimum 150 <| fill ]
                                { onChange = DidInputLastName
                                , text = model.lastName
                                , placeholder = Nothing
                                , label = Input.labelAbove [] <| text tokens.lastName
                                }
                            ]
                        , el [ width <| px rightColumnWidth ] none
                        ]
                    ]
                , emailsView tokens model.emails
                , phoneNumbersView tokens model.phoneNumbers
                , addressesView tokens model.addresses
                , row [ width fill, spacing 10 ]
                    [ el [ width fill ] <|
                        row [ alignRight, spacing 5 ]
                            [ Input.button UI.textButtonAttributes
                                { onPress = Just ClickedCancel
                                , label = text tokens.cancel
                                }
                            , Input.button UI.buttonAttributes
                                { onPress = Just ClickedSaveChanges
                                , label = text tokens.save
                                }
                            ]
                    , el [ width <| px rightColumnWidth ] none
                    ]
                ]


emailsView : EditProfileTokens -> NonEmpty String -> Element Msg
emailsView tokens emails =
    row [ width fill, spacing 10 ]
        [ el
            [ width <| px 20
            , height <| px 40
            , alignTop
            ]
            (UI.faIcon [ centerX, centerY, Font.color Color.gray400 ] "fas fa-at")
        , column [ width fill, spacing 5 ]
            (List.indexedMap
                (emailView tokens emails)
                (NonEmpty.toList emails)
            )
        ]


emailView : EditProfileTokens -> NonEmpty String -> Int -> String -> Element Msg
emailView tokens emails index email =
    row [ width fill, spacing 10 ]
        [ Input.text [ width fill ]
            { onChange = DidInputEmail index
            , text = email
            , placeholder = Nothing
            , label = Input.labelHidden tokens.email
            }
        , row [ width <| px rightColumnWidth, spacing 5 ]
            [ Input.button (actionButtonAttributes ++ [ transparent <| NonEmpty.isSingleton emails ])
                { onPress = Just <| ClickedDeleteEmail index
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                }
            , Input.button (actionButtonAttributes ++ [ transparent <| shouldHideAdd emails String.isEmpty index ])
                { onPress = Just ClickedAddEmail
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-plus fa-stack-1x" ]
                }
            ]
        ]


phoneNumbersView : EditProfileTokens -> NonEmpty String -> Element Msg
phoneNumbersView tokens phoneNumbers =
    row [ width fill, spacing 10 ]
        [ el
            [ width <| px 20
            , height <| px 40
            , alignTop
            ]
            (UI.faIcon [ centerX, centerY, Font.color Color.gray400 ] "fas fa-phone")
        , column [ width fill, spacing 5 ]
            (List.indexedMap
                (phoneNumberView tokens phoneNumbers)
                (NonEmpty.toList phoneNumbers)
            )
        ]


phoneNumberView : EditProfileTokens -> NonEmpty String -> Int -> String -> Element Msg
phoneNumberView tokens phoneNumbers index phoneNumber =
    row [ width fill, spacing 10 ]
        [ Input.text [ width fill ]
            { onChange = DidInputPhoneNumber index
            , text = phoneNumber
            , placeholder = Nothing
            , label = Input.labelHidden tokens.phoneNumber
            }
        , row [ width <| px rightColumnWidth, spacing 5 ]
            [ Input.button (actionButtonAttributes ++ [ transparent <| NonEmpty.isSingleton phoneNumbers ])
                { onPress = Just <| ClickedDeletePhoneNumber index
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                }
            , Input.button (actionButtonAttributes ++ [ transparent <| shouldHideAdd phoneNumbers String.isEmpty index ])
                { onPress = Just ClickedAddPhoneNumber
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-plus fa-stack-1x" ]
                }
            ]
        ]


addressesView : EditProfileTokens -> NonEmpty Address -> Element Msg
addressesView tokens addresses =
    row [ width fill, spacing 10 ]
        [ el
            [ width <| px 20
            , height <| px 40
            , alignTop
            ]
            (UI.faIcon [ centerX, centerY, Font.color Color.gray400 ] "far fa-envelope")
        , column [ width fill, spacing 5 ]
            (List.indexedMap
                (addressView tokens addresses)
                (NonEmpty.toList addresses)
            )
        ]


addressView : EditProfileTokens -> NonEmpty Address -> Int -> Address -> Element Msg
addressView tokens addresses index address =
    row [ width fill, spacing 10 ]
        [ column
            [ width fill
            , spacing 10
            , Border.width 1
            , Border.rounded 10
            , Border.color Color.gray300
            , Background.color Color.gray50
            , padding 20
            ]
            [ Input.text [ width fill ]
                { onChange = DidInputStreet index address
                , text = address.street
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text tokens.addressStreet
                }
            , Input.text [ width fill ]
                { onChange = DidInputStreetLine2 index address
                , text = address.streetLine2
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text tokens.addressStreetLine2
                }
            , wrappedRow [ width fill, spacing 10 ]
                [ Input.text [ width fill ]
                    { onChange = DidInputPostalCode index address
                    , text = address.postalCode
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.postalCode
                    }
                , Input.text [ width fill ]
                    { onChange = DidInputCity index address
                    , text = address.city
                    , placeholder = Nothing
                    , label = Input.labelAbove [] <| text tokens.city
                    }
                ]
            , Input.text [ width fill ]
                { onChange = DidInputCountry index address
                , text = address.country
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text tokens.country
                }
            ]
        , row [ width <| px rightColumnWidth, spacing 5, height fill ]
            [ Input.button (actionButtonAttributes ++ [ transparent <| NonEmpty.isSingleton addresses ])
                { onPress = Just <| ClickedDeleteAddress index
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                }
            , Input.button (actionButtonAttributes ++ [ transparent <| shouldHideAdd addresses Address.isBlank index ])
                { onPress = Just ClickedAddAddress
                , label =
                    el [ centerX, centerY, Font.size 10 ] <|
                        UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-plus fa-stack-1x" ]
                }
            ]
        ]


shouldHideAdd : NonEmpty a -> (a -> Bool) -> Int -> Bool
shouldHideAdd nonEmpty isEmpty index =
    NonEmpty.any isEmpty nonEmpty || NonEmpty.length nonEmpty /= index + 1


actionButtonAttributes : List (Attribute msg)
actionButtonAttributes =
    [ width <| px 20, height <| px 40, alignTop ]
