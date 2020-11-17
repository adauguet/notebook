module Search exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , alignRight
        , column
        , el
        , fill
        , none
        , paddingEach
        , paddingXY
        , row
        , shrink
        , table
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
import Tokens exposing (SearchTokens)
import UI
import UI.Color as UI


type alias Model =
    { host : Host
    , searchString : String
    , persons : List Person
    }


init : Host -> ( Model, Cmd Msg )
init host =
    ( { host = host
      , searchString = ""
      , persons = []
      }
    , Api.getPersons host GotPersons
    )


type Msg
    = GotPersons (Result Error (List Person))
    | ClickedAddContact Person
    | DidPostRequest (Result Error ())


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotPersons (Err _) ->
            ( model, Cmd.none )

        GotPersons (Ok persons) ->
            ( { model | persons = persons }, Cmd.none )

        ClickedAddContact person ->
            ( model, Api.postRequest model.host person.id DidPostRequest )

        DidPostRequest _ ->
            ( model, Api.getPersons model.host GotPersons )


view : SearchTokens -> (Msg -> msg) -> msg -> Model -> Element msg
view tokens toparentMsg closeMsg model =
    column UI.cardAttributes
        [ el [ alignRight ] <|
            Input.button [ paddingXY 0 10 ]
                { onPress = Just closeMsg
                , label = text "X"
                }
        , table []
            { data = model.persons
            , columns =
                [ { header = el [ paddingXY 0 13 ] <| text <| tokens.results <| List.length model.persons
                  , width = fill
                  , view = \person -> el [ paddingXY 0 13 ] <| text <| person.lastName ++ ", " ++ person.firstName
                  }
                , { header = none
                  , width = shrink
                  , view =
                        \person ->
                            case person.mRequest of
                                Just (Request.Sent request) ->
                                    case request.status of
                                        SentRequest.Created _ ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text <| tokens.asked)

                                        SentRequest.Accepted _ ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text tokens.connected)

                                Just (Request.Received request) ->
                                    case request.status of
                                        ReceivedRequest.Created _ ->
                                            el [ paddingEach { top = 3, right = 0, bottom = 3, left = 200 }, width fill ] <|
                                                el [ alignRight ] <|
                                                    row []
                                                        [ Input.button UI.textButtonAttributes
                                                            { onPress = Nothing
                                                            , label = text tokens.deny
                                                            }
                                                        , Input.button UI.buttonAttributes
                                                            { onPress = Nothing
                                                            , label = text tokens.accept
                                                            }
                                                        ]

                                        ReceivedRequest.Accepted ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text tokens.connected)

                                        ReceivedRequest.Denied ->
                                            el
                                                [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }
                                                , width fill
                                                ]
                                                (el [ alignRight ] <| text tokens.denied)

                                Nothing ->
                                    el [ paddingEach { top = 3, right = 0, bottom = 3, left = 200 }, width fill ] <|
                                        el [ alignRight ] <|
                                            Input.button UI.buttonAttributes
                                                { onPress = Just <| toparentMsg <| ClickedAddContact person
                                                , label = text tokens.ask
                                                }
                  }
                ]
            }
        ]
