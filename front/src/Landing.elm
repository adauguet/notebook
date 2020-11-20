module Landing exposing (Msg, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , column
        , fill
        , height
        , padding
        , row
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Input as Input
import Route
import Tokens exposing (LandingTokens)
import UI
import UI.Color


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


view : LandingTokens -> Element Msg
view tokens =
    column
        [ width fill
        , padding 10
        , Background.color UI.Color.white
        , height fill
        ]
        [ row [ alignRight, spacing 10 ]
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
