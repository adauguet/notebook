module Main exposing (main)

import Browser
import Browser.Dom exposing (Element)
import CreateAccount
import Element
    exposing
        ( Element
        , alignRight
        , column
        , fill
        , height
        , layout
        , none
        , padding
        , row
        , spacing
        , text
        , width
        )
import Element.Input as Input
import Html exposing (Html)
import Login
import UI


type alias Model =
    { state : State
    , host : String
    }


type State
    = Home
    | CreateAccount CreateAccount.Model
    | Login Login.Model


init : String -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , state = Home
      }
    , Cmd.none
    )


type Msg
    = HomeMsgPressedLogIn
    | HomeMsgPressedSignUp
    | GotLoginMsg Login.Msg
    | GotCreateAccountMsg CreateAccount.Msg


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case ( model.state, msg ) of
        ( Home, HomeMsgPressedLogIn ) ->
            ( { model | state = Login <| Login.init model.host }, Cmd.none )

        ( Home, HomeMsgPressedSignUp ) ->
            ( { model | state = CreateAccount <| CreateAccount.init model.host }, Cmd.none )

        ( Login subModel, GotLoginMsg subMsg ) ->
            Login.update subMsg subModel
                |> updateWith model Login GotLoginMsg

        ( CreateAccount subModel, GotCreateAccountMsg subMsg ) ->
            CreateAccount.update subMsg subModel
                |> updateWith model CreateAccount GotCreateAccountMsg

        _ ->
            ( model, Cmd.none )


updateWith : Model -> (m -> State) -> (msg -> Msg) -> ( m, Cmd msg ) -> ( Model, Cmd Msg )
updateWith model toState toMsg ( m, cmd ) =
    ( { model | state = toState m }, Cmd.map toMsg cmd )


view : Model -> Html Msg
view model =
    let
        element =
            case model.state of
                Home ->
                    home

                CreateAccount m ->
                    CreateAccount.view m
                        |> Element.map GotCreateAccountMsg

                Login m ->
                    Login.view m
                        |> Element.map GotLoginMsg
    in
    layout
        [ width fill
        , height fill
        ]
        element


home : Element Msg
home =
    column [ width fill, padding 10 ]
        [ row [ alignRight, spacing 10 ]
            [ Input.button UI.textButtonAttributes
                { onPress = Just HomeMsgPressedLogIn
                , label = text "Log in"
                }
            , Input.button UI.buttonAttributes
                { onPress = Just HomeMsgPressedSignUp
                , label = text "Create an account"
                }
            ]
        ]


main : Program String Model Msg
main =
    Browser.element
        { init = init
        , view = view
        , update = update
        , subscriptions = \_ -> Sub.none
        }
