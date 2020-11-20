module UI.Color exposing
    ( black
    , foo
    , hexToColor
    , red
    , white
    )

import Element exposing (Color, rgb255, rgba255)


red : Color
red =
    rgb255 204 0 0


foo : Color
foo =
    rgba255 0 0 0 0.2


white : Color
white =
    rgb255 255 255 255


black : Color
black =
    rgb255 0 0 0



-- helpers


hexToColor : Int -> Color
hexToColor =
    hexToRgb >> (\( r, g, b ) -> rgb255 r g b)


hexToRgb : Int -> ( Int, Int, Int )
hexToRgb hex =
    let
        ( r, remainder ) =
            divModBy (256 * 256) hex

        ( g, b ) =
            divModBy 256 remainder
    in
    ( r, g, b )


divModBy : Int -> Int -> ( Int, Int )
divModBy by n =
    ( n // by, modBy by n )
