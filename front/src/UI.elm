module UI exposing (buttonAttributes, textButtonAttributes)

import Element
    exposing
        ( Attribute
        , paddingXY
        )
import Element.Border as Border


buttonAttributes : List (Attribute msg)
buttonAttributes =
    [ paddingXY 20 10, Border.width 1, Border.solid, Border.rounded 3 ]


textButtonAttributes : List (Attribute msg)
textButtonAttributes =
    [ paddingXY 20 10 ]
