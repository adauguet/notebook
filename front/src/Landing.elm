module Landing exposing (Msg, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Color
        , Device
        , DeviceClass(..)
        , Element
        , alignRight
        , alignTop
        , centerX
        , column
        , el
        , fill
        , height
        , maximum
        , mouseOver
        , none
        , padding
        , paddingEach
        , paddingXY
        , paragraph
        , rgb255
        , row
        , scrollbarY
        , spacing
        , text
        , width
        , wrappedRow
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Route
import Tokens exposing (LandingTokens)
import UI
import UI.Color as Color
import UI.Color.Tailwind as Color


type Msg
    = ClickedLogIn
    | ClickedCreateAccount


update : Msg -> Key -> Cmd Msg
update msg key =
    case msg of
        ClickedLogIn ->
            Route.push key Route.Login

        ClickedCreateAccount ->
            Route.push key Route.CreateAccount


view : Device -> LandingTokens -> Element Msg
view device tokens =
    el
        [ width fill
        , Background.color Color.white
        , height fill
        , scrollbarY
        ]
    <|
        column
            [ width (fill |> maximum 1200)
            , Background.color Color.white
            , height fill
            , centerX
            , paddingXY 20 0
            ]
            [ wrappedRow [ width fill, paddingXY 0 20 ]
                [ paragraph
                    [ Font.size 24
                    , Font.bold
                    , Font.family
                        [ Font.typeface "Montserrat"
                        , Font.sansSerif
                        ]
                    ]
                    [ el [ Font.color red ] <| text "Co"
                    , el [ Font.color blue ] <| text "Répertoire"
                    , el [ Font.color gray ] <| text ".com"
                    ]
                , case device.class of
                    Phone ->
                        none

                    _ ->
                        row [ alignRight, spacing 10 ]
                            [ Input.button UI.textButtonAttributes
                                { onPress = Just ClickedLogIn
                                , label = text tokens.logIn
                                }
                            , Input.button UI.buttonAttributes
                                { onPress = Just ClickedCreateAccount
                                , label = text tokens.createAnAccount
                                }
                            ]
                ]
            , let
                ( topPadding, mainSpacing, fontSize ) =
                    case device.class of
                        Phone ->
                            ( 20, 50, 40 )

                        _ ->
                            ( 100, 150, 40 )
              in
              column [ width fill, height fill, paddingEach { noPadding | top = topPadding, bottom = 50 }, spacing mainSpacing ] <|
                [ row [ height fill ]
                    [ column [ width fill, spacing 40 ] <|
                        [ column [ spacing 0, Font.color gray, Font.medium, Font.size fontSize ]
                            [ paragraph [] [ text "Le carnet d'adresses" ]
                            , paragraph []
                                [ el [ Font.color red ] <| text "partagé, "
                                , el [ Font.color blue ] <| text "sécurisé,"
                                , text " à jour."
                                ]
                            ]
                        , wrappedRow [ spacing 10 ]
                            [ Input.button
                                [ paddingXY 24 12
                                , Border.rounded 3
                                , Border.width 1
                                , mouseOver
                                    [ Background.color Color.gray100
                                    ]
                                ]
                                { onPress = Just ClickedLogIn
                                , label = text tokens.logIn
                                }
                            , Input.button
                                [ paddingXY 24 12
                                , Border.rounded 3
                                , Border.width 1
                                , Border.color Color.gray500
                                , Background.color Color.gray500
                                , Font.color Color.white
                                , UI.shadowLg
                                , mouseOver
                                    [ Background.color Color.gray600
                                    ]
                                ]
                                { onPress = Just ClickedCreateAccount
                                , label = text tokens.createAnAccount
                                }
                            ]
                        ]
                    ]
                , let
                    spacing_ =
                        case device.class of
                            Phone ->
                                30

                            _ ->
                                80
                  in
                  wrappedRow [ height fill, width fill, spacing spacing_, Font.light ]
                    [ column [ Font.center, Font.size 24, alignTop, width fill, spacing 5 ]
                        [ paragraph [] [ text "Ajouter vos contacts," ]
                        , paragraph [] [ text "une bonne fois pour toutes." ]
                        ]
                    , column [ Font.center, Font.size 24, alignTop, width fill, spacing 5 ]
                        [ paragraph [] [ text "Gérez vos coordonnées," ]
                        , paragraph [] [ text "pas celles des autres." ]
                        ]
                    , column [ Font.center, Font.size 24, alignTop, width fill, spacing 5 ]
                        [ paragraph [] [ text "Gardez le contrôle." ]
                        , paragraph [] [ text "Seuls vos contacts peuvent consulter vos coordonnées." ]
                        ]
                    ]
                ]
            ]


noPadding : { top : Int, left : Int, right : Int, bottom : Int }
noPadding =
    { top = 0, left = 0, right = 0, bottom = 0 }


red : Color
red =
    rgb255 235 76 99


blue : Color
blue =
    rgb255 85 191 209


gray : Color
gray =
    rgb255 67 67 78
