module Profile exposing (Model, Msg, init, modal, update, view)

import Api
import Element
    exposing
        ( Element
        , alignBottom
        , alignRight
        , column
        , el
        , fill
        , height
        , none
        , paragraph
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Input as Input
import Email
import Host exposing (Host)
import Http exposing (Error)
import UI
import UI.Color as UI
import User exposing (User)
import UserDetails exposing (UserDetails)


type alias Model =
    { host : Host
    , firstName : String
    , lastName : String
    , email : String
    , phoneNumber : String
    , modal : Modal
    }


type Modal
    = None
    | DeleteAccount DeleteAccountModel


type alias DeleteAccountModel =
    { email : String
    , password : String
    }


init : Host -> User -> ( Model, Cmd Msg )
init host user =
    ( { host = host
      , firstName = user.firstName
      , lastName = user.lastName
      , email = ""
      , phoneNumber = ""
      , modal = None
      }
    , Api.getUserDetails host GotUserDetails
    )


type Msg
    = GotUserDetails (Result Error UserDetails)
    | DidInputFirstName String
    | DidInputLastName String
    | DidInputEmail String
    | DidInputPhoneNumber String
    | ClickedCancel
    | ClickedSaveChanges
    | ClickedDeleteAccount
    | DidUpdateUserDetails (Result Error ())
    | GotDeleteAccountMsg DeleteAccountMsg
    | DeleteAccountMsgClickedCancel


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

        DidInputEmail email ->
            ( { model | email = email }, Cmd.none )

        DidInputPhoneNumber phoneNumber ->
            ( { model | phoneNumber = phoneNumber }, Cmd.none )

        ClickedCancel ->
            ( model, Cmd.none )

        ClickedSaveChanges ->
            case UserDetails.make model.firstName model.lastName model.email model.phoneNumber of
                Ok details ->
                    ( model, Api.putUserDetails model.host details DidUpdateUserDetails )

                Err _ ->
                    ( model, Cmd.none )

        ClickedDeleteAccount ->
            ( { model | modal = DeleteAccount { email = "", password = "" } }, Cmd.none )

        GotUserDetails (Ok details) ->
            ( { model
                | firstName = details.firstName
                , lastName = details.lastName
                , email =
                    List.head details.emails
                        |> Maybe.map Email.raw
                        |> Maybe.withDefault ""
                , phoneNumber =
                    List.head details.phoneNumbers
                        |> Maybe.withDefault ""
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


updateDeleteAccount : DeleteAccountMsg -> DeleteAccountModel -> DeleteAccountModel
updateDeleteAccount msg model =
    case msg of
        DeleteAccountMsgDidInputEmail email ->
            { model | email = email }

        DeleteAccountMsgDidInputPassword password ->
            { model | password = password }

        DeleteAccountMsgClickedConfirmDeleteAccount ->
            model


modal : Model -> Maybe (Element Msg)
modal model =
    case model.modal of
        DeleteAccount subModel ->
            Just <| deleteView subModel

        None ->
            Nothing


view : Model -> Element Msg
view model =
    column [ spacing 20, height fill ]
        [ row [ spacing 10 ]
            [ Input.text []
                { onChange = DidInputFirstName
                , text = model.firstName
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text "First name"
                }
            , Input.text []
                { onChange = DidInputLastName
                , text = model.lastName
                , placeholder = Nothing
                , label = Input.labelAbove [] <| text "Last name"
                }
            ]
        , Input.text []
            { onChange = DidInputEmail
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Email"
            }
        , Input.text []
            { onChange = DidInputPhoneNumber
            , text = model.phoneNumber
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Phone number"
            }
        , el [ width fill ] <|
            row [ alignRight ]
                [ Input.button UI.textButtonAttributes
                    { onPress = Just ClickedCancel
                    , label = text "Cancel"
                    }
                , Input.button UI.buttonAttributes
                    { onPress = Just ClickedSaveChanges
                    , label = text "Save"
                    }
                ]
        , el [ alignBottom ] <|
            Input.button UI.buttonAttributes
                { onPress = Just ClickedDeleteAccount
                , label = text "Delete my account"
                }
        ]


deleteView : DeleteAccountModel -> Element Msg
deleteView model =
    column UI.cardAttributes
        [ row [ width fill ]
            [ text "Are your absolutely sure?"
            , el [ alignRight ] <|
                Input.button UI.textButtonAttributes
                    { onPress = Just DeleteAccountMsgClickedCancel
                    , label = text "X"
                    }
            ]
        , paragraph [] [ text "Please enter your email and password to confirm." ]
        , Input.email []
            { onChange = DeleteAccountMsgDidInputEmail >> GotDeleteAccountMsg
            , text = model.email
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Email"
            }
        , Input.currentPassword []
            { onChange = DeleteAccountMsgDidInputPassword >> GotDeleteAccountMsg
            , text = model.password
            , placeholder = Nothing
            , label = Input.labelAbove [] <| text "Password"
            , show = False
            }
        , el [ alignRight ] <|
            Input.button UI.buttonAttributes
                { onPress = Just <| GotDeleteAccountMsg <| DeleteAccountMsgClickedConfirmDeleteAccount
                , label = text "Delete my account"
                }
        ]
