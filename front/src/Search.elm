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
        , paddingXY
        , rgb255
        , shrink
        , text
        , width
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Http exposing (Error)
import List.Extra as List
import Person exposing (Person)
import Route
import Task
import Time exposing (Posix)
import UI
import UI.Color as UI


type alias Model =
    { key : Key
    , host : String
    , searchString : String
    , persons : List Person
    }


init : Key -> String -> ( Model, Cmd Msg )
init key host =
    ( { key = key
      , host = host
      , searchString = ""
      , persons = []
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
            ( { model | persons = List.setAt index { person | requestedDate = Just posix } model.persons }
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
                            case person.requestedDate of
                                Just _ ->
                                    el [ paddingXY 0 13, width fill ] <| el [ alignRight ] <| text "Asked"

                                Nothing ->
                                    el [ paddingXY 0 3 ] <|
                                        Input.button
                                            [ Background.color <| UI.blue2
                                            , Font.color <| rgb255 255 255 255
                                            , paddingXY 20 10
                                            , Border.rounded 3
                                            ]
                                            { onPress = Just <| ClickedAddContact index person
                                            , label = text "Ask"
                                            }
                  }
                ]
            }
        ]
