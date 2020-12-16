module Contacts exposing (Model, Msg, init, update, view)

import Address
import Api
import Browser.Navigation exposing (Key)
import Contact exposing (Contact)
import Element
    exposing
        ( Element
        , alignRight
        , centerY
        , clipX
        , el
        , fill
        , height
        , indexedTable
        , link
        , minimum
        , none
        , padding
        , paddingEach
        , pointer
        , px
        , row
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


view : ContactsTokens -> Model -> Element Msg
view tokens model =
    case model.contacts of
        [] ->
            el (UI.cardAttributes ++ [ width fill, Font.color Color.gray500 ]) <| text tokens.noContacts

        contacts ->
            indexedTable
                [ width fill
                , Border.rounded 10
                , padding 50
                , Background.color Color.white
                , Border.width 1
                , Border.color Color.gray300
                ]
                { data = contacts
                , columns =
                    [ { header = UI.header 0 tokens.name
                      , width = fill
                      , view =
                            \index contact ->
                                cell 0 contact model.currentIndex index <| text <| contact.lastName ++ ", " ++ contact.firstName
                      }
                    , { header = UI.header 50 tokens.email
                      , width = shrink |> minimum 150
                      , view =
                            \index contact ->
                                let
                                    string =
                                        case contact.emails of
                                            [] ->
                                                ""

                                            [ email ] ->
                                                Email.raw email

                                            x :: xs ->
                                                Email.raw x ++ " (+" ++ String.fromInt (List.length xs) ++ ")"
                                in
                                cell 50 contact model.currentIndex index <| text string
                      }
                    , { header = UI.header 50 tokens.phoneNumber
                      , width = shrink |> minimum 150
                      , view =
                            \index contact ->
                                let
                                    content =
                                        case contact.phoneNumbers of
                                            [] ->
                                                text ""

                                            [ phoneNumber ] ->
                                                text <| PhoneNumber.raw phoneNumber

                                            x :: xs ->
                                                row [ width fill ]
                                                    [ text <| PhoneNumber.raw x
                                                    , el [ alignRight ] <| text <| " (+" ++ String.fromInt (List.length xs) ++ ")"
                                                    ]
                                in
                                cell 50 contact model.currentIndex index content
                      }
                    , { header = UI.header 50 tokens.address
                      , width = shrink |> minimum 150
                      , view =
                            \index contact ->
                                let
                                    string =
                                        case contact.addresses of
                                            [] ->
                                                ""

                                            [ address ] ->
                                                Address.format address

                                            x :: xs ->
                                                Address.format x ++ " (+" ++ String.fromInt (List.length xs) ++ ")"
                                in
                                cell 50 contact model.currentIndex index <| text string
                      }
                    ]
                }


cell : Int -> Contact -> Int -> Int -> Element Msg -> Element Msg
cell leftPadding contact currentIndex index content =
    Route.link
        [ height <| px 40
        , paddingEach { top = 0, left = leftPadding, right = 0, bottom = 0 }
        , pointer
        , onMouseEnter <| DidEnterRow index
        , onMouseLeave DidLeaveRow
        , Background.color
            (if currentIndex == index then
                Color.gray50

             else
                Color.white
            )
        , clipX
        ]
        { route = Route.Home <| Route.Person contact.id
        , label = el [ centerY, width fill ] <| content
        }
