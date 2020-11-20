module GroupFocus exposing
    ( groupIdAttribute
    , onGroupFocusIn
    , onGroupFocusOut
    )

import Element
import Html.Attributes
import Html.Events
import Json.Decode as Decode


decodeAncestorProperty : Decode.Decoder p -> Decode.Decoder (List p)
decodeAncestorProperty decoder =
    Decode.oneOf
        [ decoder |> Decode.map (\p -> [ p ])
        , Decode.succeed []
        ]
        |> Decode.andThen
            (\ps ->
                Decode.oneOf
                    [ Decode.at [ "parentNode" ] (decodeAncestorProperty decoder)
                        |> Decode.andThen (\parents -> Decode.succeed (ps ++ parents))
                    , Decode.succeed ps
                    ]
            )


decodeGroupIdChanged : (String -> msg) -> Decode.Decoder msg
decodeGroupIdChanged msg =
    Decode.map2
        (\a b ->
            if List.head a /= List.head b then
                List.head a

            else
                Nothing
        )
        (Decode.at [ "target" ] <|
            decodeAncestorProperty (Decode.at [ "dataset", "groupId" ] Decode.string)
        )
        (Decode.at [ "relatedTarget" ] <|
            decodeAncestorProperty (Decode.at [ "dataset", "groupId" ] Decode.string)
        )
        |> Decode.andThen
            (\maybeChanged ->
                case maybeChanged of
                    Just a ->
                        Decode.succeed (msg a)

                    Nothing ->
                        Decode.fail "no change"
            )


onGroupFocusOut : (String -> msg) -> Element.Attribute msg
onGroupFocusOut msg =
    Element.htmlAttribute <|
        Html.Events.on "focusout" (decodeGroupIdChanged msg)


onGroupFocusIn : (String -> msg) -> Element.Attribute msg
onGroupFocusIn msg =
    Element.htmlAttribute <|
        Html.Events.on "focusin" (decodeGroupIdChanged msg)


groupIdAttribute : String -> Element.Attribute msg
groupIdAttribute groupId =
    Element.htmlAttribute <| Html.Attributes.attribute "data-group-id" groupId
