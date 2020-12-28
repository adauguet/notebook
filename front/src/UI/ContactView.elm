module UI.ContactView exposing (contactView)

import Address exposing (Address)
import Element
    exposing
        ( Element
        , alignRight
        , alignTop
        , column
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
import PhoneNumber exposing (PhoneNumber)
import String.Extra as String
import UI
import UI.Color.Tailwind as Color
import UserDetails exposing (UserDetails)


contactView : msg -> UserDetails -> Element msg
contactView clickedClose details =
    column UI.modalAttributes
        [ row [ width fill, spacing 20 ]
            [ row [ spacing 10 ]
                [ text <| String.toUpper details.lastName
                , text <| String.toTitleCase details.firstName
                ]
            , Input.button [ alignRight ]
                { onPress = Just clickedClose
                , label = UI.faIcon [ Font.color Color.gray500 ] "fas fa-times"
                }
            ]
        , row [ spacing 30 ]
            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-at"
            , column [ spacing 10 ]
                (List.map emailView details.emails)
            ]
        , row [ spacing 30 ]
            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "fas fa-phone"
            , column [ spacing 10 ]
                (List.map phoneNumberView details.phoneNumbers)
            ]
        , row [ spacing 30 ]
            [ UI.faIcon [ alignTop, Font.color Color.gray400 ] "far fa-envelope"
            , column [ spacing 10 ]
                (List.map addressView details.addresses)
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
