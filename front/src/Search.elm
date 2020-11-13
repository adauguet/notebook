module Search exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , indexedTable
        , none
        , paddingEach
        , paddingXY
        , row
        , shrink
        , text
        , width
        )
import Element.Input as Input
import Host exposing (Host)
import Http exposing (Error)
import Language exposing (Language(..))
import List.Extra as List
import Person exposing (Person)
import Request
import Request.ReceivedRequest as ReceivedRequest
import Request.SentRequest as SentRequest
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import UI
import UI.Color as UI


type alias Model =
    { host : Host
    , searchString : String
    , persons : List Person
    , language : Language
    , mTime : Maybe Posix
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , searchString = ""
      , persons = []
      , language = EN
      , mTime = Nothing
      }
    , Api.getPersons host GotPersons
    )


type Msg
    = GotPersons (Result Error (List Person))
    | ClickedAddContact Int Person
    | DidPostRequest (Result Error ())
    | GotTime Int Person Posix


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotPersons (Err _) ->
            ( model, Cmd.none )

        GotPersons (Ok persons) ->
            ( { model | persons = persons }, Cmd.none )

        ClickedAddContact index person ->
            ( model, Task.perform (GotTime index person) Time.now )

        GotTime _ person _ ->
            ( model, Api.postRequest model.host person.id DidPostRequest )

        DidPostRequest _ ->
            ( model, Api.getPersons model.host GotPersons )


view : (Msg -> msg) -> msg -> Model -> Element msg
view toparentMsg closeMsg model =
    column UI.cardAttributes
        [ el [ alignRight ] <|
            Input.button [ paddingXY 0 10 ]
                { onPress = Just closeMsg
                , label = text "X"
                }
        , indexedTable []
            { data = model.persons
            , columns =
                [ { header = el [ paddingXY 0 13 ] <| text <| "Results (" ++ (String.fromInt <| List.length model.persons) ++ ")"
                  , width = fill
                  , view = \_ person -> el [ paddingXY 0 13 ] <| text <| person.lastName ++ ", " ++ person.firstName
                  }
                , { header = none
                  , width = shrink
                  , view =
                        \index person ->
                            let
                                format posix =
                                    model.mTime
                                        |> Maybe.map (\time -> formatTimeIntervalRelative model.language posix time ++ " ")
                                        |> Maybe.withDefault ""
                            in
                            case person.mRequest of
                                Just (Request.Sent request) ->
                                    case request.status of
                                        SentRequest.Created posix ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text <| "Asked" ++ format posix)

                                        SentRequest.Accepted _ ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text "Connected")

                                Just (Request.Received request) ->
                                    case request.status of
                                        ReceivedRequest.Created _ ->
                                            el [ paddingEach { top = 3, right = 0, bottom = 3, left = 200 }, width fill ] <|
                                                el [ alignRight ] <|
                                                    row []
                                                        [ Input.button UI.textButtonAttributes
                                                            { onPress = Nothing
                                                            , label = text "Deny"
                                                            }
                                                        , Input.button UI.buttonAttributes
                                                            { onPress = Nothing
                                                            , label = text "Accept"
                                                            }
                                                        ]

                                        ReceivedRequest.Accepted ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text "Connected")

                                        ReceivedRequest.Denied ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text "Denied")

                                Nothing ->
                                    el [ paddingEach { top = 3, right = 0, bottom = 3, left = 200 }, width fill ] <|
                                        el [ alignRight ] <|
                                            Input.button UI.buttonAttributes
                                                { onPress = Just <| toparentMsg <| ClickedAddContact index person
                                                , label = text "Ask"
                                                }
                  }
                ]
            }
        ]
