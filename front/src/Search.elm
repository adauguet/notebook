module Search exposing (Model, Msg, init, update, view)

import Api
import Browser.Navigation exposing (Key)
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
        , rgb255
        , row
        , shrink
        , spacing
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Http exposing (Error)
import Language exposing (Language(..))
import List.Extra as List
import Person exposing (Person)
import Person.Status as PersonStatus
import Route
import Task
import Time exposing (Posix)
import TimeInterval.Format exposing (formatTimeIntervalRelative)
import UI
import UI.Color as UI


type alias Model =
    { key : Key
    , host : String
    , searchString : String
    , persons : List Person
    , language : Language
    , mTime : Maybe Posix
    }


init : Key -> String -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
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
    | ClickedClose


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotPersons (Err _) ->
            ( model, Cmd.none )

        GotPersons (Ok persons) ->
            ( { model | persons = persons }, Cmd.none )

        ClickedAddContact index person ->
            ( model, Task.perform (GotTime index person) Time.now )

        GotTime index person posix ->
            ( { model | persons = List.setAt index { person | status = PersonStatus.RequestSent posix } model.persons }
            , Api.postRequest model.host person.id DidPostRequest
            )

        DidPostRequest _ ->
            ( model, Api.getPersons model.host GotPersons )

        ClickedClose ->
            ( model, Route.pushHome model.key )


view : Model -> Element Msg
view model =
    column UI.cardAttributes
        [ el [ alignRight ] <|
            Input.button [ paddingXY 0 10 ]
                { onPress = Just ClickedClose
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
                            case person.status of
                                PersonStatus.None ->
                                    el [ paddingEach { top = 3, right = 0, bottom = 3, left = 200 }, width fill ] <|
                                        el [ alignRight ] <|
                                            Input.button UI.buttonAttributes
                                                { onPress = Just <| ClickedAddContact index person
                                                , label = text "Ask"
                                                }

                                PersonStatus.RequestSent posix ->
                                    el [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }, width fill ] <| el [ alignRight ] <| text <| "Asked" ++ format posix

                                PersonStatus.RequestReceived posix ->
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

                                PersonStatus.Connected ->
                                    el [ paddingEach { top = 13, right = 0, bottom = 13, left = 200 }, width fill ] <| el [ alignRight ] <| text "Connected"
                  }
                ]
            }
        ]
