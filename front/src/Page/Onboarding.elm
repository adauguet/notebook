module Page.Onboarding exposing (Model, init, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , centerX
        , centerY
        , column
        , el
        , fill
        , height
        , padding
        , px
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Host exposing (Host)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type alias Model =
    { key : Key
    , host : Host
    }


init : Key -> Host -> Model
init key host =
    { key = key
    , host = host
    }


view : Model -> Element msg
view _ =
    el [ width fill, height fill, Background.color Color.gray700 ] <|
        column
            [ centerX
            , centerY
            , spacing 30
            , Border.rounded 5
            , UI.shadowLg
            , padding 50
            , Background.color Color.white
            , width (px 500)
            ]
            [ text "Onboarding" ]
