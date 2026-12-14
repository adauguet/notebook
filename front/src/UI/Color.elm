module UI.Color exposing
    ( black
    , cr_blue100
    , cr_blue150
    , cr_blue200
    , cr_blue250
    , cr_blue300
    , cr_blue350
    , cr_blue400
    , cr_blue450
    , cr_blue50
    , cr_blue500
    , cr_blue550
    , cr_blue600
    , cr_blue650
    , cr_blue700
    , cr_blue750
    , cr_blue800
    , cr_blue850
    , cr_blue900
    , cr_blue950
    , gray
    , hexToColor
    , red
    , white
    )

import Element exposing (Color, rgb255)


white : Color
white =
    rgb255 255 255 255


black : Color
black =
    rgb255 0 0 0


red : Color
red =
    rgb255 235 76 99


gray : Color
gray =
    rgb255 67 67 78


cr_blue50 : Color
cr_blue50 =
    hexToColor 0x00EEF9FA


cr_blue100 : Color
cr_blue100 =
    hexToColor 0x00DDF2F6


cr_blue150 : Color
cr_blue150 =
    hexToColor 0x00CCECF1


cr_blue200 : Color
cr_blue200 =
    hexToColor 0x00BBE5ED


cr_blue250 : Color
cr_blue250 =
    hexToColor 0x00AADFE8


cr_blue300 : Color
cr_blue300 =
    hexToColor 0x0099D9E3


cr_blue350 : Color
cr_blue350 =
    hexToColor 0x0088D2DF


cr_blue400 : Color
cr_blue400 =
    hexToColor 0x0077CCDA


cr_blue450 : Color
cr_blue450 =
    hexToColor 0x0066C5D6


cr_blue500 : Color
cr_blue500 =
    hexToColor 0x0055BFD1


cr_blue550 : Color
cr_blue550 =
    hexToColor 0x004DACBC


cr_blue600 : Color
cr_blue600 =
    hexToColor 0x004499A7


cr_blue650 : Color
cr_blue650 =
    hexToColor 0x003B8692


cr_blue700 : Color
cr_blue700 =
    hexToColor 0x0033737D


cr_blue750 : Color
cr_blue750 =
    hexToColor 0x002B6069


cr_blue800 : Color
cr_blue800 =
    hexToColor 0x00224C54


cr_blue850 : Color
cr_blue850 =
    hexToColor 0x0019393F


cr_blue900 : Color
cr_blue900 =
    hexToColor 0x0011262A


cr_blue950 : Color
cr_blue950 =
    hexToColor 0x00081315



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
