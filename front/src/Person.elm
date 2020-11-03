module Person exposing (Person, PersonId, decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type alias Person =
    { id : PersonId
    , firstName : String
    , lastName : String
    , requestedDate : Maybe Posix
    }


decoder : Decoder Person
decoder =
    D.map4 Person
        (D.field "id" (D.map PersonId D.int))
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)
        (D.field "requested_date" <| D.maybe Posix.decoder)


type PersonId
    = PersonId Int


toValue : PersonId -> Value
toValue (PersonId id) =
    E.int id
