module Page.CGU exposing (view)

import Element
    exposing
        ( Attribute
        , Element
        , centerX
        , column
        , el
        , fill
        , maximum
        , paddingXY
        , paragraph
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Home.Route as Route
import Route exposing (link)
import UI
import UI.Color as Color


view : Element msg
view =
    column
        [ width <| maximum 800 <| fill
        , centerX
        , spacing 40
        , paddingXY 10 50
        , Background.color Color.white
        ]
        [ link UI.containedButtonAttributes
            { route = Route.Home Route.Contacts
            , label = text "Retour"
            }
        , UI.logo 22
        , el [ Font.size 36, Font.bold ] <| text "Conditions Générales d'Utilisation"
        , paragraph [] [ text "CoRépertoire est un service gratuit à destination des particuliers. Il permet le partage des coordonnées personnelles entre utilisateurs sous forme de réseau privé." ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Utilisation des données"
            , paragraph [] [ text "CoRépertoire ne fait aucun usage de vos données personnelles." ]
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Sécurisation des données"
            , paragraph [] [ text "CoRépertoire met tout en oeuvre pour sécuriser au mieux vos données personnelles. Votre mot de passe est haché dans le respect des bonnes pratiques actuelles." ]
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Cookies"
            , paragraph [] [ text "CoRépertoire n'utilise aucun cookies, à l'exception de ceux strictement nécessaires au bon fonctionnement du service." ]
            ]
        ]


subtitleAttributes : List (Attribute msg)
subtitleAttributes =
    [ Font.size 20, Font.bold ]
