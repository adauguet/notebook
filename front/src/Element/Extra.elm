module Element.Extra exposing (transparent)

import Element exposing (Attribute)
import Html.Attributes


transparent : Bool -> Attribute msg
transparent isTransparent =
    Html.Attributes.style "visibility"
        (if isTransparent then
            "hidden"

         else
            "visible"
        )
        |> Element.htmlAttribute
