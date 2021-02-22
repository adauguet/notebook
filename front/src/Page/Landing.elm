module Page.Landing exposing (Msg, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Device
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
        , paddingEach
        , paddingXY
        , paragraph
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
import Route exposing (link)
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
                [ UI.logo 22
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
                        [ column [ spacing 5, Font.color Color.gray, Font.medium, Font.size fontSize ]
                            [ paragraph [] [ text "Le carnet d'adresses" ]
                            , paragraph []
                                [ el [ Font.color Color.red ] <| text "en réseau, "
                                , el [ Font.color Color.cr_blue500 ] <| text "privé, sécurisé,"
                                , text " à jour."
                                ]
                            ]
                        , column [ spacing 10, Font.size 18, Font.light ]
                            [ paragraph [] [ text "CoRépertoire vous permet de vous constituer un carnet d'adresses toujours à jour." ]
                            , paragraph [] [ text "Nous ne faisons aucun usage de vos données : vos coordonnées sont privées, et elles le resteront !" ]
                            ]
                        , wrappedRow [ spacing 10 ]
                            [ Input.button
                                [ paddingXY 24 12
                                , Border.rounded 3
                                , Border.width 1
                                , mouseOver
                                    [ Background.color Color.gray100
                                    ]
                                , width fill
                                , Font.center
                                ]
                                { onPress = Just ClickedLogIn
                                , label = text tokens.logIn
                                }
                            , Input.button
                                [ paddingXY 24 12
                                , Border.rounded 3
                                , Border.width 1
                                , Border.color Color.cr_blue500
                                , Background.color Color.cr_blue500
                                , Font.color Color.white
                                , Font.center
                                , UI.shadowLg
                                , mouseOver
                                    [ Background.color Color.cr_blue550
                                    , Border.color Color.cr_blue550
                                    ]
                                , width fill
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
                        [ paragraph [] [ text "Gérez uniquement vos coordonnées." ]
                        , paragraph [] [ text "Celles de vos contacts sont automatiquement mises à jour." ]
                        ]
                    , column [ Font.center, Font.size 24, alignTop, width fill, spacing 5 ]
                        [ paragraph [] [ text "Gardez le contrôle." ]
                        , paragraph [] [ text "Seuls vos contacts peuvent consulter vos coordonnées." ]
                        ]
                    ]
                , row [ centerX, spacing 30 ]
                    [ link [ centerX, Font.color Color.gray400 ]
                        { route = Route.Legal
                        , label = text "Mentions légales"
                        }
                    , link [ centerX, Font.color Color.gray400 ]
                        { route = Route.CGU
                        , label = text "CGU"
                        }
                    ]
                ]
            ]


noPadding : { top : Int, left : Int, right : Int, bottom : Int }
noPadding =
    { top = 0, left = 0, right = 0, bottom = 0 }
