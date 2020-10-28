module Landing exposing (Msg, update, view)

import Browser.Navigation exposing (Key)
import Element
    exposing
        ( Element
        , alignRight
        , column
        , fill
        , padding
        , row
        , spacing
        , text
        , width
        )
import Element.Input as Input
import Route
import UI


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


view : Element Msg
view =
    column [ width fill, padding 10 ]
        [ row [ alignRight, spacing 10 ]
            [ Input.button UI.textButtonAttributes
                { onPress = Just ClickedLogIn
                , label = text "Log in"
                }
            , Input.button UI.buttonAttributes
                { onPress = Just ClickedCreateAccount
                , label = text "Create an account"
                }
            ]
        ]
