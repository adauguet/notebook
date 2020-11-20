module Profile exposing (Model, Msg, init, modal, update, view)

import Address exposing (Address)
import Api
import CurrentUser exposing (CurrentUser)
import Element
    exposing
        ( Attribute
        , Element
        , alignBottom
        , alignRight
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
import Email
import Host exposing (Host)
import Http exposing (Error)
import List.Extra as List
import PhoneNumber
import Tokens exposing (DeleteAccountTokens, ProfileTokens)
import UI
import UserDetails exposing (UserDetails)


type alias Model =
    { host : Host
    , firstName : String
    , lastName : String
    , emails : List String
    , phoneNumbers : List String
    , addresses : List Address
    , modal : Modal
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
      , firstName = user.firstName
      , lastName = user.lastName
      , emails = []
      , phoneNumbers = []
      , addresses = [ Address "" "" "" "" "" ]
      , modal = None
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
            ( model, Cmd.none )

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
              }
            , Cmd.none
            )

        GotUserDetails (Err _) ->
            ( model, Cmd.none )

        DidUpdateUserDetails (Ok _) ->
            ( model, Cmd.none )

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
    let
        rightColumnWidth =
            100
    in
    column [ spacing 20, height fill ]
        [ row [ width fill, spacing 10 ]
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
        , column [ width fill, spacing 5 ]
            [ text tokens.emails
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
        , column [ width fill, spacing 5 ]
            [ text tokens.phoneNumbers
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
        , column [ width fill, spacing 30 ]
            [ text tokens.addresses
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
        , el [ alignBottom ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedDeleteAccount
                , label = text tokens.deleteMyAccount
                }
        ]


actionButtonAttributes : List (Attribute msg)
actionButtonAttributes =
    [ width <| px 20, height <| px 20 ]


shouldDisplayAdd : List a -> (a -> Bool) -> Int -> Bool
shouldDisplayAdd list isEmpty index =
    List.length list == index + 1 && List.all (isEmpty >> not) list


deleteView : DeleteAccountTokens -> DeleteAccountModel -> Element Msg
deleteView tokens model =
    column UI.cardAttributes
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
