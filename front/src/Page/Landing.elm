module Page.Landing exposing (Msg, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Device
        , DeviceClass(..)
        , Element
        , alignRight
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
        , px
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
import UI.Footer as Footer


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
    column
        [ width fill

        -- , Background.color Color.white
        , Background.tiled "img/pattern.svg"
        , height fill
        , scrollbarY
        ]
        [ column
            [ width (fill |> maximum 1200)

            -- , Background.color Color.white
            , height fill
            , centerX
            , paddingXY 20 0
            ]
            [ wrappedRow [ width fill, spacing 16, paddingXY 0 20 ]
                [ UI.logo 22
                , case device.class of
                    Phone ->
                        Input.button UI.containedButtonAttributes
                            { onPress = Just ClickedLogIn
                            , label = text tokens.logIn
                            }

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
                            ( 100, 100, 40 )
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
                        , column [ spacing 10, Font.size 24, Font.light ]
                            [ paragraph [] [ text "CoRépertoire vous permet de vous constituer un carnet d'adresses toujours à jour." ]
                            , paragraph [] [ text "Nous ne faisons aucun usage de vos données : vos coordonnées sont privées, et elles le resteront !" ]
                            ]
                        , Input.button
                            [ paddingXY 36 18
                            , Border.rounded 3
                            , Border.width 1
                            , Border.color Color.cr_blue500
                            , Background.color Color.cr_blue500
                            , Font.color Color.white
                            , Font.center
                            , Font.size 24
                            , Font.light
                            , UI.shadowLg
                            , mouseOver
                                [ Background.color Color.cr_blue550
                                , Border.color Color.cr_blue550
                                ]
                            ]
                            { onPress = Just ClickedCreateAccount
                            , label = text tokens.createAnAccount
                            }
                        ]
                    ]
                , let
                    spacing_ =
                        case device.class of
                            Phone ->
                                30

                            _ ->
                                80

                    attributes =
                        [ Font.center, Font.size 24, width fill, height fill, spacing 24 ]
                  in
                  wrappedRow [ height fill, width fill, spacing spacing_, Font.light ]
                    [ column attributes
                        [ paragraph [ Font.size 48, height <| px 50 ] [ text "🤝" ]
                        , paragraph [ spacing 8 ] [ text "Ajouter vos contacts, une bonne fois pour toutes." ]
                        ]
                    , column attributes
                        [ paragraph [ Font.size 36, height <| px 50 ] [ text "🔄" ]
                        , paragraph [ spacing 8 ] [ text "Gérez uniquement vos coordonnées. Celles de vos contacts sont automatiquement mises à jour." ]
                        ]
                    , column attributes
                        [ paragraph [ Font.size 48, height <| px 50 ] [ text "🔒" ]
                        , paragraph [ spacing 8 ] [ text "Gardez le contrôle. Seuls vos contacts peuvent consulter vos coordonnées." ]
                        ]
                    ]
                ]
            ]
        , Footer.view
        ]


noPadding : { top : Int, left : Int, right : Int, bottom : Int }
noPadding =
    { top = 0, left = 0, right = 0, bottom = 0 }
