module UI.Footer exposing (view)

import Element
    exposing
        ( Element
        , alignTop
        , centerX
        , column
        , el
        , fill
        , height
        , image
        , link
        , padding
        , paddingXY
        , px
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Font as Font
import Route
import UI.Color.Tailwind as Color


view : Element msg
view =
    el [ padding 36, Background.color Color.gray700, width fill ] <|
        row [ centerX, spacing 32 ]
            [ column [ alignTop, spacing 16 ]
                [ Route.link [ Font.color Color.gray400 ]
                    { route = Route.Legal
                    , label = text "Mentions légales"
                    }
                , Route.link [ Font.color Color.gray400 ]
                    { route = Route.CGU
                    , label = text "CGU"
                    }
                ]
            , column [ alignTop ]
                [ link []
                    { url = "https://apps.apple.com/ao/app/corépertoire/id1553918394"
                    , label =
                        image [ height <| px 50, paddingXY 12 0 ]
                            { src = "img/app_store_badge.svg"
                            , description = "Télécharger dans l'App Store"
                            }
                    }
                , link []
                    { url = "https://play.google.com/store/apps/details?id=com.adauguet.notebook"
                    , label =
                        image [ height <| px 74 ]
                            { src = "img/google-play-badge.png"
                            , description = "Disponible sur Google Play"
                            }
                    }
                ]
            ]
