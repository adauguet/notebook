module UI exposing
    ( buttonAttributes
    , call
    , cardAttributes
    , containedButtonAttributes
    , faIcon
    , header
    , logo
    , mailTo
    , modalAttributes
    , shadow2xl
    , shadowInner
    , shadowLg
    , shadowMd
    , shadowOutline
    , shadowSm
    , shadowXl
    , shadowXs
    , stacked
    , textButtonAttributes
    )

import Element
    exposing
        ( Attribute
        , Color
        , Element
        , centerX
        , centerY
        , el
        , fill
        , height
        , html
        , link
        , minimum
        , mouseOver
        , padding
        , paddingXY
        , paragraph
        , px
        , rgb255
        , rgba
        , shrink
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Email exposing (Email)
import Html exposing (i, span)
import Html.Attributes exposing (class, style)
import PhoneNumber exposing (PhoneNumber)
import UI.Color as Color
import UI.Color.Tailwind as Color
import UI.Shadow


buttonAttributes : List (Attribute msg)
buttonAttributes =
    [ paddingXY 20 10
    , Border.rounded 3
    , Background.color Color.gray500
    , Font.color Color.white
    , shadowLg
    , mouseOver
        [ Background.color Color.gray600
        ]
    ]


containedButtonAttributes : List (Attribute msg)
containedButtonAttributes =
    [ paddingXY 16 8
    , Border.rounded 3
    , Border.width 1
    ]


textButtonAttributes : List (Attribute msg)
textButtonAttributes =
    [ paddingXY 20 10
    , Border.rounded 3
    , mouseOver
        [ Background.color Color.gray100
        ]
    ]


modalAttributes : List (Attribute msg)
modalAttributes =
    [ centerX
    , centerY
    , spacing 30
    , Border.rounded 5
    , shadowLg
    , padding 50
    , Background.color Color.white
    , width (shrink |> minimum 400)
    ]


cardAttributes : List (Attribute msg)
cardAttributes =
    [ Border.rounded 10
    , padding 50
    , Background.color Color.white
    , Border.width 1
    , Border.color Color.gray300
    ]


header : String -> Element msg
header string =
    el
        [ width fill
        , paddingXY 20 0
        , height <| px 40
        ]
        (el
            [ Font.color Color.gray400
            , width fill
            , centerY
            ]
            (text string)
        )


logo : Int -> Element msg
logo fontSize =
    paragraph
        [ Font.size fontSize
        , Font.bold
        , Font.family
            [ Font.typeface "Montserrat"
            , Font.sansSerif
            ]
        , Font.letterSpacing 0
        ]
        [ el [ Font.color red ] <| text "Co"
        , el [ Font.color blue ] <| text "Répertoire"
        , el [ Font.color gray ] <| text ".com"
        ]


red : Color
red =
    rgb255 235 76 99


blue : Color
blue =
    rgb255 85 191 209


gray : Color
gray =
    rgb255 67 67 78



-- mailTo


mailTo : List (Attribute msg) -> { email : Email, label : Element msg } -> Element msg
mailTo attributes { email, label } =
    link attributes
        { url = "mailto:" ++ Email.raw email
        , label = label
        }


call : List (Attribute msg) -> { phoneNumber : PhoneNumber, label : Element msg } -> Element msg
call attributes { phoneNumber, label } =
    link attributes
        { url = "tel:" ++ PhoneNumber.format phoneNumber
        , label = label
        }



-- icons


faIcon : List (Attribute msg) -> String -> Element msg
faIcon attributes string =
    el attributes <| html <| i [ class string ] []


stacked : List (Attribute msg) -> List String -> Element msg
stacked attributes strings =
    el attributes <|
        html <|
            span [ class "fa-stack", style "vertical-align" "top" ]
                (List.map (\string -> i [ class string ] []) strings)



-- shadows


shadowXs : Attribute msg
shadowXs =
    Border.shadow { offset = ( 0, 0 ), blur = 0, size = 1, color = rgba 0 0 0 0.05 }


shadowSm : Attribute msg
shadowSm =
    Border.shadow { offset = ( 0, 1 ), blur = 2, size = 0, color = rgba 0 0 0 0.05 }


shadow : Attribute msg
shadow =
    UI.Shadow.shadows
        [ { offset = ( 0, 1 ), blur = 3, size = 0, color = rgba 0 0 0 0.1 }
        , { offset = ( 0, 1 ), blur = 2, size = 0, color = rgba 0 0 0 0.06 }
        ]


shadowMd : Attribute msg
shadowMd =
    UI.Shadow.shadows
        [ { offset = ( 0, 4 ), blur = 6, size = -1, color = rgba 0 0 0 0.1 }
        , { offset = ( 0, 2 ), blur = 4, size = -1, color = rgba 0 0 0 0.06 }
        ]


shadowLg : Attribute msg
shadowLg =
    UI.Shadow.shadows
        [ { offset = ( 0, 10 ), blur = 15, size = -3, color = rgba 0 0 0 0.1 }
        , { offset = ( 0, 4 ), blur = 6, size = -2, color = rgba 0 0 0 0.05 }
        ]


shadowXl : Attribute msg
shadowXl =
    UI.Shadow.shadows
        [ { offset = ( 0, 20 ), blur = 25, size = -5, color = rgba 0 0 0 0.1 }
        , { offset = ( 0, 10 ), blur = 10, size = -5, color = rgba 0 0 0 0.04 }
        ]


shadow2xl : Attribute msg
shadow2xl =
    Border.shadow { offset = ( 0, 25 ), blur = 50, size = -12, color = rgba 0 0 0 0.25 }


shadowInner : Attribute msg
shadowInner =
    Border.innerShadow { offset = ( 0, 2 ), blur = 4, size = 0, color = rgba 0 0 0 0.06 }


shadowOutline : Attribute msg
shadowOutline =
    Border.shadow { offset = ( 0, 0 ), blur = 0, size = 3, color = rgba 66 153 225 0.5 }
