module Search exposing (Model, Msg, init, update, view)

import Api
import Element
    exposing
        ( Element
        , column
        , el
        , fill
        , indexedTable
        , none
        , padding
        , paddingXY
        , rgb255
        , shrink
        , text
        )
import Element.Background as Background
import Element.Border as Border
import Element.Font as Font
import Element.Input as Input
import Http exposing (Error)
import List.Extra as List
import Person exposing (Person)
import Task
import Time exposing (Posix)
import UI


type alias Model =
    { host : String
    , searchString : String
    , persons : List Person
    }


init : String -> ( Model, Cmd Msg )
init host =
    ( { host = host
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


view : Model -> Element Msg
view model =
    column UI.cardAttributes
        [ indexedTable []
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
                                    el [ paddingXY 23 13 ] <| text "Asked"

                                Nothing ->
                                    el [ padding 3 ] <|
                                        Input.button
                                            [ Background.color <| rgb255 80 80 255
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
