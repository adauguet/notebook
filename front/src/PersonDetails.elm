module PersonDetails exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignTop
        , centerX
        , column
        , el
        , fill
        , mouseOver
        , none
        , paddingXY
        , row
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
import Person exposing (Person(..), ReceivedRequest)
import PhoneNumber exposing (PhoneNumber)
import Route
import SentRequest exposing (SentRequest)
import Tokens exposing (PersonDetailsTokens, ReceivedRequestViewTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import User exposing (User)
import UserDetails exposing (UserDetails)
import UserId exposing (UserId)


type alias Model =
    { key : Key
    , host : Host
    , id : UserId
    , mPerson : Maybe Person
    }


init : Key -> Host -> UserId -> ( Model, Cmd Msg )
init key host id =
    ( { key = key
      , host = host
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


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        ClickedConnect user ->
            ( model, Api.postRequest model.host user.id DidConnect )

        DidConnect (Ok _) ->
            ( model, Route.push model.key <| Route.Home <| Route.Person model.id )

        DidConnect (Err _) ->
            ( model, Cmd.none )

        ClickedAccept receivedRequest ->
            ( model, Api.acceptRequest model.host receivedRequest.id DidAccept )

        DidAccept (Ok _) ->
            ( model, Route.push model.key <| Route.Home <| Route.Person model.id )

        DidAccept (Err _) ->
            ( model, Cmd.none )

        ClickedIgnore receivedRequest ->
            ( model, Api.ignoreRequest model.host receivedRequest.id DidIgnore )

        DidIgnore (Ok _) ->
            ( model, Route.push model.key <| Route.Home <| Route.Person model.id )

        DidIgnore (Err _) ->
            ( model, Cmd.none )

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
                    userView tokens.connect user

                AskedUser sentRequest ->
                    sentRequestView tokens.invited sentRequest

                AskingUser receivedRequest ->
                    receivedRequestView tokens.receivedRequestViewTokens receivedRequest

                Contact details ->
                    contactView tokens.noContactInfo details

        Nothing ->
            none


userView : String -> User -> Element Msg
userView connectToken user =
    row (spacing 40 :: UI.cardAttributes)
        [ UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , el [ centerX ] <| text <| user.firstName ++ " " ++ user.lastName
        , el [ centerX ] <|
            Input.button UI.buttonAttributes
                { onPress = Just <| ClickedConnect user
                , label = text connectToken
                }
        ]


sentRequestView : String -> SentRequest -> Element Msg
sentRequestView invitedToken sentRequest =
    row (spacing 40 :: UI.cardAttributes)
        [ UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , text <| sentRequest.firstName ++ " " ++ sentRequest.lastName
        , text invitedToken
        ]


receivedRequestView : ReceivedRequestViewTokens -> ReceivedRequest -> Element Msg
receivedRequestView tokens receivedRequest =
    row (spacing 40 :: UI.cardAttributes)
        [ UI.faIcon [ Font.color Color.gray200, centerX ] "fas fa-user-circle fa-5x"
        , text <| receivedRequest.firstName ++ " " ++ receivedRequest.lastName
        , case receivedRequest.ignoredAt of
            Nothing ->
                row [ spacing 5 ]
                    [ Input.button
                        [ paddingXY 20 10
                        , Border.rounded 3
                        , mouseOver
                            [ Background.color Color.gray100
                            ]
                        , centerX
                        , width fill
                        ]
                        { onPress = Just <| ClickedIgnore receivedRequest
                        , label = el [ centerX ] <| text tokens.ignore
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
                        , centerX
                        , width fill
                        ]
                        { onPress = Just <| ClickedAccept receivedRequest
                        , label = el [ centerX ] <| text tokens.accept
                        }
                    ]

            Just _ ->
                text tokens.ignored
        ]


contactView : String -> UserDetails -> Element msg
contactView noContactInfo details =
    column (spacing 40 :: UI.cardAttributes)
        [ text <| details.firstName ++ " " ++ details.lastName
        , if UserDetails.isEmpty details then
            text noContactInfo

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
