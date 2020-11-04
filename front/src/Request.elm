module Request exposing (Request, decoder)

import Json.Decode as D exposing (Decoder)
import Posix
import Time exposing (Posix)


type RequestId
    = RequestId Int


type alias Request =
    { id : RequestId
    , firstName : String
    , lastName : String
    , date : Posix
    }


decoder : Decoder Request
decoder =
    D.map4 Request
        (D.field "id" (D.map RequestId D.int))
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)
        (D.field "date" Posix.decoder)
