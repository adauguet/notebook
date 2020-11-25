module Profile exposing (Model, Msg, init, modal, subscriptions, update, view)

import Address exposing (Address)
import Api
import Browser.Navigation exposing (Key)
import CurrentUser exposing (CurrentUser)
import DeleteAccount
import Element
    exposing
        ( Element
        , alignTop
        , column
        , el
        , fill
        , none
        , row
        , spacing
        , text
        , width
        )
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import Home.Route as Route
import Host exposing (Host)
import Http exposing (Error)
import List.Extra as List
import PhoneNumber exposing (PhoneNumber)
import Route
import Tokens exposing (DeleteAccountTokens, ProfileTokens)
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
    , modal : Modal
    }


type Modal
    = None
    | DeleteAccount DeleteAccount.Model


init : Key -> Host -> CurrentUser -> ( Model, Cmd Msg )
init key host user =
    ( { key = key
      , host = host
      , mDetails = Nothing
      , firstName = user.firstName
      , lastName = user.lastName
      , modal = None
      }
    , Api.getCurrentUserDetails host GotUserDetails
    )


type Msg
    = GotUserDetails (Result Error UserDetails)
    | ClickedDeleteAccount
    | GotDeleteAccountMsg DeleteAccount.Msg
    | DeleteAccountMsgClickedCancel
    | ClickedEdit


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ClickedDeleteAccount ->
            ( { model | modal = DeleteAccount <| DeleteAccount.init model.key model.host }
            , Cmd.none
            )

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

        GotDeleteAccountMsg subMsg ->
            case model.modal of
                DeleteAccount subModel ->
                    let
                        ( m, cmd ) =
                            DeleteAccount.update subMsg subModel
                    in
                    ( { model | modal = DeleteAccount m }, Cmd.map GotDeleteAccountMsg cmd )

                None ->
                    ( model, Cmd.none )

        DeleteAccountMsgClickedCancel ->
            ( { model | modal = None }, Cmd.none )

        ClickedEdit ->
            ( model, Route.pushHome model.key Route.EditProfile )


modal : DeleteAccountTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.modal of
        DeleteAccount subModel ->
            Just <| DeleteAccount.view tokens GotDeleteAccountMsg DeleteAccountMsgClickedCancel subModel

        None ->
            Nothing


view : ProfileTokens -> Model -> Element Msg
view tokens model =
    case model.mDetails of
        Just details ->
            detailsView tokens details

        Nothing ->
            none


detailsView : ProfileTokens -> UserDetails -> Element Msg
detailsView tokens details =
    column [ spacing 20 ]
        [ column (spacing 40 :: width fill :: UI.cardAttributes)
            [ text <| details.firstName ++ " " ++ details.lastName
            , if UserDetails.isEmpty details then
                text tokens.youDoNotHaveAnyInformation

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
                    ]
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedEdit
                , label = text tokens.editMyAccount
                }
            ]
        , column
            (UI.cardAttributes
                ++ [ spacing 40
                   , width fill
                   ]
            )
            [ el [ Font.color Color.red600 ] <| text "Danger zone"
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedDeleteAccount
                , label = text tokens.deleteMyAccount
                }
            ]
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


subscriptions : Model -> Sub Msg
subscriptions model =
    case model.modal of
        DeleteAccount _ ->
            DeleteAccount.subscriptions |> Sub.map GotDeleteAccountMsg

        _ ->
            Sub.none
