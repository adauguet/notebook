module Page.Card exposing (Model, Msg, init, update, view)

import Address exposing (Address)
import Api
import Card exposing (Card)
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
import Http
import PhoneNumber exposing (PhoneNumber)
import String.Extra as String
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    Maybe Card


init : Host -> Card.Id -> ( Model, Cmd Msg )
init host id =
    ( Nothing, Api.getCard host id GotCard )


type Msg
    = GotCard (Result Http.Error Card)


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotCard (Ok card) ->
            ( Just card, Cmd.none )

        GotCard (Err _) ->
            ( model, Cmd.none )


view : Model -> Element Msg
view model =
    case model of
        Just card ->
            column
                [ padding 30
                , Background.color Color.white
                , spacing 40
                , width fill
                ]
                [ row [ spacing 32, paddingXY 32 0 ]
                    [ UI.imageURL card.imageURL 100
                    , column [ spacing 10, Font.size 22 ]
                        [ text <| String.toUpper card.familyName
                        , text <| String.toTitleCase card.givenName
                        ]
                    ]
                , column [ spacing 40, height fill, width fill ]
                    [ case card.phoneNumbers of
                        [] ->
                            none

                        phoneNumbers ->
                            row [ spacing 20, width fill ]
                                [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
                                , column [ spacing 20, width fill ]
                                    (List.map phoneNumberView phoneNumbers)
                                ]
                    , case card.emails of
                        [] ->
                            none

                        emails ->
                            row [ spacing 20, width fill ]
                                [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-at"
                                , column [ spacing 20, width fill ]
                                    (List.map emailView emails)
                                ]
                    , case card.addresses of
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

        Nothing ->
            none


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
