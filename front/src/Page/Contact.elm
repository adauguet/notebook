module Page.Contact exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Contact exposing (Contact(..), ContactUser)
import Element
    exposing
        ( Element
        , alignTop
        , column
        , fill
        , height
        , none
        , padding
        , paddingXY
        , paragraph
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Email exposing (Email)
import Host exposing (Host)
import Http exposing (Error)
import PhoneNumber exposing (PhoneNumber)
import String.Extra as String
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color
import UserId exposing (UserId)


type alias Model =
    { host : Host
    , id : UserId
    , mPerson : Maybe Contact.ContactUser
    }


init : Host -> UserId -> ( Model, Cmd Msg )
init host id =
    ( { host = host
      , id = id
      , mPerson = Nothing
      }
    , Api.getUser host id GotUser
    )


type Msg
    = GotUser (Result Error Contact.ContactUser)


update : Msg -> Model -> ( Model, Cmd parentMsg )
update msg model =
    case msg of
        GotUser (Ok person) ->
            ( { model | mPerson = Just person }, Cmd.none )

        GotUser (Err _) ->
            ( model, Cmd.none )


view : Model -> Element Msg
view model =
    case model.mPerson of
        Just user ->
            contactView user

        Nothing ->
            none


contactView : ContactUser -> Element msg
contactView details =
    column
        [ padding 30
        , Background.color Color.white
        , spacing 40
        , width fill
        ]
        [ row [ spacing 32, paddingXY 32 0 ]
            [ UI.imageURL details.avatarURL 100
            , column [ spacing 10, Font.size 22 ]
                [ text <| String.toUpper details.familyName
                , text <| String.toTitleCase details.givenName
                ]
            ]
        , column [ spacing 40, height fill, width fill ]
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
    UI.mailTo [ Font.color Color.cr_blue500, Font.bold, width fill, height fill ]
        { email = email
        , label = text <| Email.raw email
        }


phoneNumberView : PhoneNumber -> Element msg
phoneNumberView phoneNumber =
    UI.call [ Font.color Color.cr_blue500, Font.bold ]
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
