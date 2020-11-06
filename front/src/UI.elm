module UI exposing
    ( buttonAttributes
    , cardAttributes
    , shadow2xl
    , shadowInner
    , shadowLg
    , shadowMd
    , shadowOutline
    , shadowSm
    , shadowXl
    , shadowXs
    , textButtonAttributes
    )

import Element
    exposing
        ( Attribute
        , centerX
        , centerY
        , mouseOver
        , padding
        , paddingXY
        , px
        , rgb255
        , rgba
        , spacing
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import UI.Color as Color
import UI.Shadow


buttonAttributes : List (Attribute msg)
buttonAttributes =
    [ paddingXY 20 10
    , Border.rounded 3
    , Background.color <| rgb255 102 100 98
    , Font.color Color.white
    , shadowLg
    , mouseOver
        [ Background.color <| rgb255 82 80 78
        ]
    ]


textButtonAttributes : List (Attribute msg)
textButtonAttributes =
    [ paddingXY 20 10
    , Border.rounded 3
    , mouseOver
        [ Background.color <| rgb255 241 243 244
        ]
    ]


cardAttributes : List (Attribute msg)
cardAttributes =
    [ centerX
    , centerY
    , spacing 30
    , width (px 450)
    , Border.rounded 5
    , shadowLg
    , padding 50
    , Background.color Color.white
    ]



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
