module Page.Legal exposing (view)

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
        , el [ Font.size 36, Font.bold ] <| text "Mentions légales"
        , paragraph [] [ text "Conformément aux dispositions de la loi n° 2004-575 du 21 juin 2004 pour la confiance en l’économie numérique, il est précisé aux utilisateurs du site corepertoire.com l’identité des différents intervenants dans le cadre de sa réalisation et de son suivi." ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Edition du site"
            , paragraph [] [ text "Le site corepertoire.com est édité par Antoine DAUGUET, entrepreneur, domicilié au 1 rue de la Paix 75002 PARIS, SIREN 000 000 000.\n" ]
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Responsable de publication"
            , text "Antoine DAUGUET"
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Hébergeur"
            , paragraph [] [ text "Le site corepertoire.com est hébergé par la société Scaleway." ]
            , paragraph [] [ text "Adresse : 8 rue de la Ville l’Evêque, 75008 PARIS, FRANCE" ]
            , paragraph [] [ text "Le stockage des données personnelles des Utilisateurs est exclusivement réalisé sur les centre de données (« clusters ») localisés dans des Etats membres de l’Union Européenne de la société Scaleway." ]
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "Nous contacter"
            , text "contact@corepertoire.com"
            ]
        , column [ spacing 10 ]
            [ el subtitleAttributes <| text "CNIL"
            , paragraph [] [ text "Conformément aux dispositions de la loi 78-17 du 6 janvier 1978 modifiée, l’Utilisateur dispose d’un droit d’accès, de modification et de suppression des informations collectées par CoRépertoire. Pour exercer ce droit, il reviendra à l’Utilisateur d’envoyer un message à l’adresse suivante : contact@corepertoire.fr." ]
            ]
        ]


subtitleAttributes : List (Attribute msg)
subtitleAttributes =
    [ Font.size 20, Font.bold ]
