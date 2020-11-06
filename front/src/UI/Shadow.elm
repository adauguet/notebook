module UI.Shadow exposing (shadows, shadowsToString)

import Element exposing (Attribute, Color)
import Html.Attributes


type alias Shadow =
    { offset : ( Float, Float )
    , blur : Float
    , size : Float
    , color : Color
    }


shadowToString : Shadow -> String
shadowToString { offset, blur, size, color } =
    let
        offsetX =
            String.fromFloat <| Tuple.first offset

        offsetY =
            String.fromFloat <| Tuple.second offset

        c =
            Element.toRgb color
    in
    String.join " "
        [ offsetX ++ "px"
        , offsetY ++ "px"
        , String.fromFloat blur ++ "px"
        , String.fromFloat size ++ "px"
        , String.join ""
            [ "rgba("
            , String.join ", "
                [ String.fromFloat (c.red * 255)
                , String.fromFloat (c.green * 255)
                , String.fromFloat (c.blue * 255)
                , String.fromFloat c.alpha
                ]
            , ")"
            ]
        ]


shadows : List Shadow -> Attribute msg
shadows =
    shadowsToString
        >> Html.Attributes.style "box-shadow"
        >> Element.htmlAttribute


shadowsToString : List Shadow -> String
shadowsToString =
    List.map shadowToString
        >> String.join ", "
