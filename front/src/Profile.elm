module Profile exposing (Model, Msg, init, modal, update, view)

import Address exposing (Address)
import Api
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Attribute
        , Element
        , alignRight
        , alignTop
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , none
        , paragraph
        , px
        , row
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import Host exposing (Host)
import Http exposing (Error)
import List.Extra as List
import PhoneNumber exposing (PhoneNumber)
import Tokens exposing (DeleteAccountTokens, ProfileTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UserDetails exposing (UserDetails)


type alias Model =
    { host : Host
    , mDetails : Maybe UserDetails
    , firstName : String
    , lastName : String
    , emails : List String
    , phoneNumbers : List String
    , addresses : List Address
    , modal : Modal
    , isEditing : Bool
    }


type Modal
    = None
    | DeleteAccount DeleteAccountModel


type alias DeleteAccountModel =
    { email : String
    , password : String
    }


init : Host -> CurrentUser -> ( Model, Cmd Msg )
init host user =
    ( { host = host
      , mDetails = Nothing
      , firstName = user.firstName
      , lastName = user.lastName
      , emails = []
      , phoneNumbers = []
      , addresses = [ Address "" "" "" "" "" ]
      , modal = None
      , isEditing = False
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
    | ClickedDeleteAccount
    | DidUpdateUserDetails (Result Error ())
    | GotDeleteAccountMsg DeleteAccountMsg
    | DeleteAccountMsgClickedCancel
    | ClickedDeleteEmail Int
    | ClickedAddEmail
    | ClickedDeletePhoneNumber Int
    | ClickedAddPhoneNumber
    | DidInputStreet Int Address String
    | DidInputStreetLine2 Int Address String
    | DidInputPostalCode Int Address String
    | DidInputCity Int Address String
    | DidInputCountry Int Address String
    | ClickedEdit


type DeleteAccountMsg
    = DeleteAccountMsgDidInputEmail String
    | DeleteAccountMsgDidInputPassword String
    | DeleteAccountMsgClickedConfirmDeleteAccount


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        DidInputFirstName firstName ->
            ( { model | firstName = firstName }, Cmd.none )

        DidInputLastName lastName ->
            ( { model | lastName = lastName }, Cmd.none )

        DidInputEmail index email ->
            ( { model | emails = List.setAt index email model.emails }, Cmd.none )

        DidInputPhoneNumber index phoneNumber ->
            ( { model | phoneNumbers = List.setAt index phoneNumber model.phoneNumbers }, Cmd.none )

        ClickedCancel ->
            ( { model | isEditing = False }, Cmd.none )

        ClickedSaveChanges ->
            case UserDetails.make model.firstName model.lastName model.emails model.phoneNumbers model.addresses of
                Ok details ->
                    ( model, Api.putCurrentUserDetails model.host details DidUpdateUserDetails )

                Err _ ->
                    ( model, Cmd.none )

        ClickedDeleteAccount ->
            ( { model | modal = DeleteAccount { email = "", password = "" } }, Cmd.none )

        GotUserDetails (Ok details) ->
            ( { model
                | firstName = details.firstName
                , lastName = details.lastName
                , emails = preventEmpty <| List.map Email.raw details.emails
                , phoneNumbers = preventEmpty <| List.map PhoneNumber.raw details.phoneNumbers
                , addresses = details.addresses
                , mDetails = Just details
              }
            , Cmd.none
            )

        GotUserDetails (Err _) ->
            ( model, Cmd.none )

        DidUpdateUserDetails (Ok _) ->
            ( { model | isEditing = False }, Api.getCurrentUserDetails model.host GotUserDetails )

        DidUpdateUserDetails (Err _) ->
            ( model, Cmd.none )

        GotDeleteAccountMsg subMsg ->
            case model.modal of
                DeleteAccount subModel ->
                    ( { model | modal = DeleteAccount <| updateDeleteAccount subMsg subModel }, Cmd.none )

                None ->
                    ( model, Cmd.none )

        DeleteAccountMsgClickedCancel ->
            ( { model | modal = None }, Cmd.none )

        ClickedDeleteEmail index ->
            ( { model | emails = List.removeAt index model.emails }, Cmd.none )

        ClickedAddEmail ->
            ( { model | emails = model.emails ++ [ "" ] }, Cmd.none )

        ClickedDeletePhoneNumber index ->
            ( { model | phoneNumbers = List.removeAt index model.phoneNumbers }, Cmd.none )

        ClickedAddPhoneNumber ->
            ( { model | phoneNumbers = model.phoneNumbers ++ [ "" ] }, Cmd.none )

        DidInputStreet index address street ->
            ( { model | addresses = List.setAt index { address | street = street } model.addresses }, Cmd.none )

        DidInputStreetLine2 index address streetLine2 ->
            ( { model | addresses = List.setAt index { address | streetLine2 = streetLine2 } model.addresses }, Cmd.none )

        DidInputPostalCode index address postalCode ->
            ( { model | addresses = List.setAt index { address | postalCode = postalCode } model.addresses }, Cmd.none )

        DidInputCity index address city ->
            ( { model | addresses = List.setAt index { address | city = city } model.addresses }, Cmd.none )

        DidInputCountry index address country ->
            ( { model | addresses = List.setAt index { address | country = country } model.addresses }, Cmd.none )

        ClickedEdit ->
            ( { model | isEditing = True }, Cmd.none )


preventEmpty : List String -> List String
preventEmpty list =
    case list of
        [] ->
            [ "" ]

        other ->
            other


updateDeleteAccount : DeleteAccountMsg -> DeleteAccountModel -> DeleteAccountModel
updateDeleteAccount msg model =
    case msg of
        DeleteAccountMsgDidInputEmail email ->
            { model | email = email }

        DeleteAccountMsgDidInputPassword password ->
            { model | password = password }

        DeleteAccountMsgClickedConfirmDeleteAccount ->
            model


modal : DeleteAccountTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.modal of
        DeleteAccount subModel ->
            Just <| deleteView tokens subModel

        None ->
            Nothing


view : ProfileTokens -> Model -> Element Msg
view tokens model =
    if model.isEditing then
        let
            rightColumnWidth =
                100
        in
        column (UI.cardAttributes ++ [ spacing 20, height fill ])
            [ row [ width fill, spacing 30 ]
                [ el [ width <| px 20 ] none
                , row [ width fill, spacing 10 ]
                    [ row [ width fill, spacing 10 ]
                        [ Input.text []
                            { onChange = DidInputFirstName
                            , text = model.firstName
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.firstName
                            }
                        , Input.text []
                            { onChange = DidInputLastName
                            , text = model.lastName
                            , placeholder = Nothing
                            , label = Input.labelAbove [] <| text tokens.lastName
                            }
                        ]
                    , el [ width <| px rightColumnWidth ] none
                    ]
                ]
            , row [ width fill, spacing 30 ]
                [ el [ width <| px 20 ] <| UI.faIcon [ Font.color Color.gray400 ] "fas fa-at"
                , column [ width fill, spacing 5 ]
                    (List.indexedMap
                        (\index email ->
                            row [ width fill, spacing 10 ]
                                [ Input.text [ width fill ]
                                    { onChange = DidInputEmail index
                                    , text = email
                                    , placeholder = Nothing
                                    , label = Input.labelHidden tokens.email
                                    }
                                , if shouldDisplayAdd model.emails String.isEmpty index then
                                    row [ width <| px rightColumnWidth, spacing 5 ]
                                        [ Input.button actionButtonAttributes
                                            { onPress = Just <| ClickedDeleteEmail index
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                                            }
                                        , Input.button actionButtonAttributes
                                            { onPress = Just ClickedAddEmail
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-plus fa-stack-1x" ]
                                            }
                                        ]

                                  else
                                    row [ width <| px rightColumnWidth ]
                                        [ Input.button actionButtonAttributes
                                            { onPress = Just <| ClickedDeleteEmail index
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                                            }
                                        ]
                                ]
                        )
                        model.emails
                    )
                ]
            , row [ width fill, spacing 30 ]
                [ el [ width <| px 20 ] <| UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
                , column [ width fill, spacing 5 ]
                    (List.indexedMap
                        (\index phoneNumber ->
                            row [ width fill, spacing 10 ]
                                [ Input.text [ width fill ]
                                    { onChange = DidInputPhoneNumber index
                                    , text = phoneNumber
                                    , placeholder = Nothing
                                    , label = Input.labelHidden tokens.phoneNumber
                                    }
                                , if shouldDisplayAdd model.phoneNumbers String.isEmpty index then
                                    row [ width <| px rightColumnWidth, spacing 5 ]
                                        [ Input.button actionButtonAttributes
                                            { onPress = Just <| ClickedDeletePhoneNumber index
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                                            }
                                        , Input.button actionButtonAttributes
                                            { onPress = Just ClickedAddPhoneNumber
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-plus fa-stack-1x" ]
                                            }
                                        ]

                                  else
                                    row [ width <| px rightColumnWidth, spacing 10 ]
                                        [ Input.button actionButtonAttributes
                                            { onPress = Just <| ClickedDeletePhoneNumber index
                                            , label =
                                                el [ centerX, centerY, Font.size 10 ] <|
                                                    UI.stacked [] [ "far fa-circle fa-stack-2x", "fas fa-minus fa-stack-1x" ]
                                            }
                                        ]
                                ]
                        )
                        model.phoneNumbers
                    )
                ]
            , row [ width fill, spacing 30 ]
                [ el [ width <| px 20 ] <| UI.faIcon [ alignTop, Font.color Color.gray400 ] "far fa-envelope"
                , column [ width fill, spacing 5 ]
                    (List.indexedMap
                        (\index address ->
                            row [ width fill, spacing 10 ]
                                [ column [ width fill, spacing 10 ]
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
                                    , row [ width fill, spacing 10 ]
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
                                , el [ width <| px rightColumnWidth ] none
                                ]
                        )
                        model.addresses
                    )
                ]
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

    else
        case model.mDetails of
            Just details ->
                column [ spacing 20 ]
                    [ column (spacing 40 :: UI.cardAttributes)
                        [ text <| details.firstName ++ " " ++ details.lastName
                        , if UserDetails.isEmpty details then
                            text "No contact info"

                          else
                            column [ spacing 40 ]
                                [ case details.emails of
                                    [] ->
                                        none

                                    emails ->
                                        row [ spacing 30 ]
                                            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-at"
                                            , column [ spacing 20 ]
                                                (List.map emailView emails)
                                            ]
                                , case details.phoneNumbers of
                                    [] ->
                                        none

                                    phoneNumbers ->
                                        row [ spacing 30 ]
                                            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
                                            , column [ spacing 20 ]
                                                (List.map phoneNumberView phoneNumbers)
                                            ]
                                , case details.addresses of
                                    [] ->
                                        none

                                    addresses ->
                                        row [ spacing 30 ]
                                            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "far fa-envelope"
                                            , column [ spacing 20 ]
                                                (List.map addressView addresses)
                                            ]
                                , Input.button UI.buttonAttributes
                                    { onPress = Just ClickedEdit
                                    , label = text tokens.editMyAccount
                                    }
                                ]
                        ]
                    , column
                        (UI.cardAttributes
                            ++ [ spacing 40
                               ]
                        )
                        [ el [ Font.color Color.red600 ] <| text "Danger zone"
                        , Input.button UI.buttonAttributes
                            { onPress = Just ClickedDeleteAccount
                            , label = text tokens.deleteMyAccount
                            }
                        ]
                    ]

            Nothing ->
                none


actionButtonAttributes : List (Attribute msg)
actionButtonAttributes =
    [ width <| px 20, height <| px 20 ]


shouldDisplayAdd : List a -> (a -> Bool) -> Int -> Bool
shouldDisplayAdd list isEmpty index =
    List.length list == index + 1 && List.all (isEmpty >> not) list


deleteView : DeleteAccountTokens -> DeleteAccountModel -> Element Msg
deleteView tokens model =
    column UI.modalAttributes
        [ row [ width fill ]
            [ text tokens.areYouAbsolutelySure
            , el [ alignRight ] <|
                Input.button UI.textButtonAttributes
                    { onPress = Just DeleteAccountMsgClickedCancel
                    , label = text "X"
                    }
            ]
        , paragraph [] [ text tokens.pleaseEnterYourEmailAndPasswordToConfirm ]
        , Input.email []
            { onChange = DeleteAccountMsgDidInputEmail >> GotDeleteAccountMsg
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.email
            }
        , Input.currentPassword []
            { onChange = DeleteAccountMsgDidInputPassword >> GotDeleteAccountMsg
            , text = model.password
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text tokens.password
            , show = False
            }
        , el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just <| GotDeleteAccountMsg <| DeleteAccountMsgClickedConfirmDeleteAccount
                , label = text tokens.deleteMyAccount
                }
        ]


emailView : Email -> Element msg
emailView email =
    UI.mailTo [ Font.color Color.blue600 ]
        { email = email
        , label = text <| Email.raw email
        }


phoneNumberView : PhoneNumber -> Element msg
phoneNumberView phoneNumber =
    UI.call [ Font.color Color.blue600 ]
        { phoneNumber = phoneNumber
        , label = text <| PhoneNumber.raw phoneNumber
        }


addressView : Address -> Element msg
addressView address =
    column [ spacing 10 ]
        [ text address.street
        , if String.isEmpty address.streetLine2 then
            none

          else
            text address.streetLine2
        , row [ spacing 5 ]
            [ text address.postalCode
            , text address.city
            ]
        , text address.country
        ]
