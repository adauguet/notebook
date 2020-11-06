module Contacts exposing (Model, Msg, init, update, view)

import Api
import Contact exposing (Contact)
import Element
    exposing
        ( Element
        , el
        , fill
        , indexedTable
        , none
        , paddingEach
        , paddingXY
        , rgb255
        , shrink
        , text
        , width
        )
import Element.Border as Border
import Element.Font as Font
import Email_ as Email
import Http exposing (Error)


type alias Model =
    { host : String
    , contacts : List Contact
    }


init : String -> ( Model, Cmd Msg )
init host =
    ( { host = host, contacts = [] }
    , Api.getContacts host GotContacts
    )


type Msg
    = GotContacts (Result Error (List Contact))


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        GotContacts (Ok contacts) ->
            ( { model | contacts = contacts }, Cmd.none )

        GotContacts (Err _) ->
            ( model, Cmd.none )


view : Model -> Element Msg
view model =
    indexedTable [ width fill ]
        { data = model.contacts
        , columns =
            [ { header = header "Name"
              , width = shrink
              , view =
                    \_ contact -> cell <| text <| contact.lastName ++ ", " ++ contact.firstName
              }
            , { header = header "Email"
              , width = fill
              , view =
                    \_ contact -> cell <| text <| Email.raw contact.email
              }
            ]
        }


header : String -> Element msg
header string =
    el
        [ paddingXY 10 10
        , Font.color <| rgb255 150 150 150
        , Border.widthEach { bottom = 1, left = 0, right = 0, top = 0 }
        , Border.color <| rgb255 200 200 200
        ]
    <|
        text string


cell : Element msg -> Element msg
cell e =
    el
        [ paddingEach
            { top = 20
            , right = 30
            , bottom = 0
            , left = 10
            }
        , width fill
        ]
    <|
        e
