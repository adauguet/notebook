module Page.Directory.Invite exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , centerX
        , centerY
        , column
        , el
        , paragraph
        , spacing
        , text
        )
import Element.Font as Font
import Element.Input as Input
import Email
import Host exposing (Host)
import Http
import UI
import UI.Color.Tailwind as Color


type alias Model =
    { host : Host
    , emailString : String
    , state : State
    }


type State
    = Initial
    | Loading
    | Success
    | Error Error


type Error
    = Email Email.Error
    | Http Http.Error


errorDescription : Error -> String
errorDescription error =
    case error of
        Email Email.Invalid ->
            "Email invalide."

        Http _ ->
            "Une erreur est survenue."


init : Host -> Model
init host =
    { host = host
    , emailString = ""
    , state = Initial
    }


type Msg
    = Input String
    | ClickedInvite
    | DidInvite (Result Http.Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        Input string ->
            ( { model | emailString = string, state = Initial }, Cmd.none )

        ClickedInvite ->
            case Email.make model.emailString of
                Ok email ->
                    ( { model | state = Loading }
                    , Api.postInvite model.host email DidInvite
                    )

                Err error ->
                    ( { model | state = Error <| Email error }, Cmd.none )

        DidInvite (Ok _) ->
            ( { model | state = Success }, Cmd.none )

        DidInvite (Err error) ->
            ( { model | state = Error <| Http error }, Cmd.none )


view : Model -> Element Msg
view model =
    case model.state of
        Initial ->
            column [ spacing 30, centerX, centerY ]
                [ paragraph [] [ text "Vous ne trouvez pas la personne que vous cherchez ?" ]
                , text "Invitez-là à rejoindre CoRépertoire !"
                , Input.email []
                    { onChange = Input
                    , text = model.emailString
                    , placeholder = Nothing
                    , label = Input.labelAbove [] (text "Email")
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedInvite
                        , label = text "Inviter"
                        }
                ]

        Loading ->
            column [ spacing 30, centerX, centerY ]
                [ paragraph [] [ text "Vous ne trouvez pas la personne que vous cherchez ?" ]
                , text "Invitez-là à rejoindre CoRépertoire !"
                , Input.email []
                    { onChange = Input
                    , text = model.emailString
                    , placeholder = Nothing
                    , label = Input.labelAbove [] (text "Email")
                    }
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedInvite
                        , label = text "Inviter"
                        }
                ]

        Error error ->
            column [ spacing 30, centerX, centerY ]
                [ paragraph [] [ text "Vous ne trouvez pas la personne que vous cherchez ?" ]
                , text "Invitez-là à rejoindre CoRépertoire !"
                , Input.email []
                    { onChange = Input
                    , text = model.emailString
                    , placeholder = Nothing
                    , label = Input.labelAbove [] (text "Email")
                    }
                , el [ Font.color Color.red600 ] <| text <| errorDescription error
                , el [ alignRight ] <|
                    Input.button UI.buttonAttributes
                        { onPress = Just ClickedInvite
                        , label = text "Inviter"
                        }
                ]

        Success ->
            column [ spacing 20, centerX, centerY ]
                [ UI.faIcon
                    [ centerX
                    , Font.color Color.green500
                    , Font.size 36
                    ]
                    "fas fa-check-circle"
                , text "Invitation envoyée !"
                ]
