module UI exposing
    ( blue
    , blue2
    , buttonAttributes
    , cardAttributes
    , foo
    , red
    , shadowLg
    , textButtonAttributes
    , white
    )

import Element
    exposing
        ( Attribute
        , Color
        , centerX
        , centerY
        , padding
        , paddingXY
        , px
        , rgb255
        , rgba255
        , spacing
        , width
        )
import Element.Background as Background
import Element.Border as Border


buttonAttributes : List (Attribute msg)
buttonAttributes =
    [ paddingXY 20 10, Border.width 1, Border.solid, Border.rounded 3 ]


textButtonAttributes : List (Attribute msg)
textButtonAttributes =
    [ paddingXY 20 10 ]


red : Color
red =
    rgb255 204 0 0


blue : Color
blue =
    rgb255 109 158 235


blue2 : Color
blue2 =
    rgb255 60 120 216


foo : Color
foo =
    rgba255 0 0 0 0.2


white : Color
white =
    rgb255 255 255 255


shadowLg : Attribute msg
shadowLg =
    Border.shadow
        { offset = ( 0, 10 )
        , blur = 15
        , size = -3
        , color = rgba255 0 0 0 0.1
        }


cardAttributes : List (Attribute msg)
cardAttributes =
    [ centerX
    , centerY
    , spacing 30
    , width (px 450)
    , Border.rounded 5
    , shadowLg
    , padding 50
    , Background.color white
    ]
