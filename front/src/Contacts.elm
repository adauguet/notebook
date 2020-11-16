module Contacts exposing (Model, Msg, init, modal, update, view)

import Api
import Browser.Navigation exposing (Key)
import Contact exposing (Contact)
import ContactDetails exposing (ContactDetails)
import Element
    exposing
        ( Element
        , alignRight
        , alignTop
        , column
        , el
        , fill
        , indexedTable
        , none
        , paddingEach
        , paddingXY
        , px
        , rgb255
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Border as Border
import Element.Events exposing (onClick)
import Element.Font as Font
import Element.Input as Input
import Email
import Host exposing (Host)
import Http exposing (Error)
import PhoneNumber
import Tokens exposing (ContactDetailsTokens, ContactsTokens)
import UI


type alias Model =
    { key : Key
    , host : Host
    , contacts : List Contact
    , modal : Modal
    }


type Modal
    = None
    | Details ContactDetails


init : Key -> Host -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , contacts = []
      , modal = None
      }
    , Api.getContacts host GotContacts
    )


type Msg
    = GotContacts (Result Error (List Contact))
    | ClickedContact Contact
    | GotContactDetails (Result Error ContactDetails)
    | ClickedCloseDetailsView


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotContacts (Ok contacts) ->
            ( { model | contacts = contacts }, Cmd.none )

        GotContacts (Err _) ->
            ( model, Cmd.none )

        ClickedContact contact ->
            ( model, Api.getContactDetails model.host contact.id GotContactDetails )

        GotContactDetails (Ok details) ->
            ( { model | modal = Details details }, Cmd.none )

        GotContactDetails (Err _) ->
            ( model, Cmd.none )

        ClickedCloseDetailsView ->
            ( { model | modal = None }, Cmd.none )


modal : ContactDetailsTokens -> Model -> Maybe (Element Msg)
modal tokens model =
    case model.modal of
        None ->
            Nothing

        Details details ->
            Just <| detailsView tokens details


view : ContactsTokens -> Model -> Element Msg
view tokens model =
    indexedTable [ width fill ]
        { data = model.contacts
        , columns =
            [ { header = header tokens.name
              , width = shrink
              , view =
                    \_ contact ->
                        el [ onClick <| ClickedContact contact ] <|
                            cell <|
                                text <|
                                    contact.lastName
                                        ++ ", "
                                        ++ contact.firstName
              }
            , { header = header tokens.email
              , width = fill
              , view =
                    \_ contact ->
                        let
                            email =
                                contact.email
                                    |> Maybe.map Email.raw
                                    |> Maybe.withDefault ""
                        in
                        cell <| text email
              }
            , { header = header tokens.phoneNumber
              , width = fill
              , view =
                    \_ contact ->
                        let
                            email =
                                contact.phoneNumber
                                    |> Maybe.map PhoneNumber.raw
                                    |> Maybe.withDefault ""
                        in
                        cell <| text email
              }
            ]
        }


header : String -> Element msg
header string =
    el
        [ paddingXY 10 10
        , Font.color <| rgb255 150 150 150
        , Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
        , Border.color <| rgb255 200 200 200
        ]
    <|
        text string


cell : Element msg -> Element msg
cell element =
    el
        [ paddingEach
            { top = 20
            , right = 30
            , bottom = 0
            , left = 10
            }
        , width fill
        ]
    <|
        element


detailsView : ContactDetailsTokens -> ContactDetails -> Element Msg
detailsView tokens details =
    column UI.cardAttributes
        [ row [ width fill ]
            [ text <| details.firstName ++ " " ++ details.lastName
            , Input.button [ alignRight ] { onPress = Just ClickedCloseDetailsView, label = text "X" }
            ]
        , row [ spacing 10 ]
            [ el [ width <| px 150, alignTop ] <| text tokens.emails
            , column [ spacing 10 ] <| List.map (\email -> text <| Email.raw email) details.emails
            ]
        , row [ spacing 10 ]
            [ el [ width <| px 150, alignTop ] <| text tokens.phoneNumbers
            , column [ spacing 10 ] <| List.map (\phoneNumber -> text <| PhoneNumber.raw phoneNumber) details.phoneNumbers
            ]
        , row [ spacing 10 ]
            [ el [ width <| px 150, alignTop ] <| text tokens.addresses
            , column [ spacing 10 ] <|
                List.map
                    (\address ->
                        column [ spacing 5 ]
                            [ text address.street
                            , text address.streetLine2
                            , row [ spacing 5 ]
                                [ text address.postalCode
                                , text address.city
                                ]
                            , text address.country
                            ]
                    )
                    details.addresses
            ]
        ]
