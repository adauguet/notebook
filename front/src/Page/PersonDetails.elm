module Page.PersonDetails exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Counters exposing (Counters)
import Element
    exposing
        ( Element
        , alignTop
        , centerX
        , centerY
        , clip
        , column
        , el
        , fill
        , height
        , mouseOver
        , none
        , padding
        , paddingXY
        , paragraph
        , px
        , row
        , spacing
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Email exposing (Email)
import Host exposing (Host)
import Http exposing (Error)
import Person exposing (Person(..), ReceivedRequest)
import PhoneNumber exposing (PhoneNumber)
import RequestedUser exposing (RequestedUser)
import String.Extra as String
import Tokens exposing (PersonDetailsTokens, ReceivedRequestViewTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import User exposing (User)
import UserDetails exposing (UserDetails)
import UserId exposing (UserId)


type alias Model =
    { host : Host
    , id : UserId
    , mPerson : Maybe Person
    }


init : Host -> UserId -> ( Model, Cmd Msg )
init host id =
    ( { host = host
      , id = id
      , mPerson = Nothing
      }
    , Api.fetchPerson host id GotPerson
    )


type Msg
    = ClickedConnect User
    | DidConnect (Result Error ())
    | ClickedAccept ReceivedRequest
    | ClickedIgnore ReceivedRequest
    | GotPerson (Result Error Person)
    | DidAccept (Result Error ())
    | DidIgnore (Result Error ())


update : (Msg -> parentMsg) -> (Result Error Counters -> parentMsg) -> Msg -> Model -> ( Model, Cmd parentMsg )
update toParentMsg gotCounters msg model =
    case msg of
        ClickedConnect user ->
            ( model, Api.postRequest model.host user.id DidConnect |> Cmd.map toParentMsg )

        DidConnect (Ok _) ->
            ( model
            , Cmd.batch
                [ Api.fetchPerson model.host model.id GotPerson |> Cmd.map toParentMsg
                , Api.getCurrentUserCounters model.host gotCounters
                ]
            )

        DidConnect (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedAccept receivedRequest ->
            ( model, Api.acceptRequest model.host receivedRequest.id DidAccept |> Cmd.map toParentMsg )

        DidAccept (Ok _) ->
            ( model
            , Cmd.batch
                [ Api.fetchPerson model.host model.id GotPerson |> Cmd.map toParentMsg
                , Api.getCurrentUserCounters model.host gotCounters
                ]
            )

        DidAccept (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        ClickedIgnore receivedRequest ->
            ( model, Api.ignoreRequest model.host receivedRequest.id DidIgnore |> Cmd.map toParentMsg )

        DidIgnore (Ok _) ->
            ( model
            , Cmd.batch
                [ Api.fetchPerson model.host model.id GotPerson |> Cmd.map toParentMsg
                , Api.getCurrentUserCounters model.host gotCounters
                ]
            )

        DidIgnore (Err _) ->
            ( model, Api.getCurrentUserCounters model.host gotCounters )

        GotPerson (Ok person) ->
            ( { model | mPerson = Just person }, Cmd.none )

        GotPerson (Err _) ->
            ( model, Cmd.none )


view : PersonDetailsTokens -> Model -> Element Msg
view tokens model =
    case model.mPerson of
        Just person ->
            case person of
                Person.User user ->
                    userView tokens.add user

                Person.RequestedUser sentRequest ->
                    sentRequestView tokens.requested sentRequest

                RequestingUser receivedRequest ->
                    receivedRequestView tokens.receivedRequestViewTokens receivedRequest

                Contact details ->
                    contactView tokens.noContactInfo details

        Nothing ->
            none


userView : String -> User -> Element Msg
userView connectToken user =
    wrappedRow
        [ Border.rounded 10
        , padding 50
        , Background.color Color.white
        , Border.width 1
        , Border.color Color.gray300
        , spacing 40
        ]
        [ el [ width fill ] <| el [ centerX ] <| UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , el [ width fill ] <|
            row [ centerX, spacing 10 ]
                [ text <| String.toUpper user.lastName
                , text <| String.toTitleCase user.firstName
                ]
        , el [ width fill ] <|
            el [ centerX ] <|
                Input.button UI.buttonAttributes
                    { onPress = Just <| ClickedConnect user
                    , label = text connectToken
                    }
        ]


sentRequestView : String -> RequestedUser -> Element Msg
sentRequestView requestedToken sentRequest =
    wrappedRow (spacing 40 :: UI.cardAttributes)
        [ el [ width fill ] <| el [ centerX ] <| UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , el [ width fill ] <|
            row [ centerX, spacing 10 ]
                [ text <| String.toUpper sentRequest.lastName
                , text <| String.toTitleCase sentRequest.firstName
                ]
        , el [ width fill ] <| el [ centerX ] <| text requestedToken
        ]


receivedRequestView : ReceivedRequestViewTokens -> ReceivedRequest -> Element Msg
receivedRequestView tokens receivedRequest =
    wrappedRow
        [ Border.rounded 10
        , padding 20
        , Background.color Color.white
        , Border.width 1
        , Border.color Color.gray300
        , spacing 40
        ]
        [ el [ width fill ] <| UI.faIcon [ centerX, Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , el [ width fill ] <|
            row [ centerX, spacing 10 ]
                [ text <| String.toUpper receivedRequest.lastName
                , text <| String.toTitleCase receivedRequest.firstName
                ]
        , case receivedRequest.ignoredAt of
            Nothing ->
                el [ width fill ] <|
                    row [ spacing 5, centerX ]
                        [ Input.button
                            [ paddingXY 20 10
                            , Border.rounded 3
                            , mouseOver
                                [ Background.color Color.gray100
                                ]
                            ]
                            { onPress = Just <| ClickedIgnore receivedRequest
                            , label = text tokens.ignore
                            }
                        , Input.button
                            [ paddingXY 20 10
                            , Border.rounded 3
                            , Background.color Color.gray500
                            , Font.color Color.white
                            , UI.shadowLg
                            , mouseOver
                                [ Background.color Color.gray600
                                ]
                            ]
                            { onPress = Just <| ClickedAccept receivedRequest
                            , label = text tokens.accept
                            }
                        ]

            Just _ ->
                text tokens.ignored
        ]


contactView : String -> UserDetails -> Element msg
contactView noContactInfo details =
    column
        [ Border.rounded 10
        , padding 30
        , Background.color Color.white
        , Border.width 1
        , Border.color Color.gray300
        , spacing 40
        , width fill
        ]
        [ case details.avatarURL of
            Just url ->
                el
                    [ width <| px 200
                    , height <| px 200
                    , Border.rounded 1000
                    , clip
                    , Background.image url
                    ]
                    none

            Nothing ->
                el [ width <| px 200, height <| px 200, clip, Border.rounded 1000, clip, Background.color Color.gray200 ] <|
                    UI.faIcon [ Font.size 110, Font.color Color.white, centerX, centerY ] "fas fa-user"
        , row [ spacing 10 ]
            [ text <| String.toUpper details.lastName
            , text <| String.toTitleCase details.firstName
            ]
        , if UserDetails.isEmpty details then
            text noContactInfo

          else
            column [ spacing 40, height fill, width fill ]
                [ case details.phoneNumbers of
                    [] ->
                        none

                    phoneNumbers ->
                        row [ spacing 20, width fill ]
                            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
                            , column [ spacing 20, width fill ]
                                (List.map phoneNumberView phoneNumbers)
                            ]
                , case details.emails of
                    [] ->
                        none

                    emails ->
                        row [ spacing 20, width fill ]
                            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-at"
                            , column [ spacing 20, width fill ]
                                (List.map emailView emails)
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
        ]


emailView : Email -> Element msg
emailView email =
    UI.mailTo [ Font.color Color.blue600, width fill, height fill ]
        { email = email
        , label = text <| Email.raw email
        }


phoneNumberView : PhoneNumber -> Element msg
phoneNumberView phoneNumber =
    UI.call [ Font.color Color.blue600 ]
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
