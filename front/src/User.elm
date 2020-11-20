module User exposing (Id, User, decoder, new, toString, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Json.Encode as E exposing (Value)
import Request exposing (Request(..))


type alias User =
    { id : Id
    , firstName : String
    , lastName : String
    }


decoder : Decoder User
decoder =
    D.succeed User
        |> DP.required "id" (D.map Id D.int)
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string


type Id
    = Id Int


new : Int -> Id
new =
    Id


toValue : Id -> Value
toValue (Id id) =
    E.int id


toString : Id -> String
toString (Id id) =
    String.fromInt id
