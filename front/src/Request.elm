module Request exposing (Request, RequestId, Status(..), decoder, toValue)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)
import Posix
import Time exposing (Posix)


type RequestId
    = RequestId Int


type Status
    = Pending
    | Denied
    | Accepted


statusDecoder : Decoder Status
statusDecoder =
    D.string
        |> D.andThen
            (\string ->
                case string of
                    "pending" ->
                        D.succeed Pending

                    "denied" ->
                        D.succeed Denied

                    "accepted" ->
                        D.succeed Accepted

                    other ->
                        D.fail <| "Could not decode request status: " ++ other
            )


type alias Request =
    { id : RequestId
    , firstName : String
    , lastName : String
    , date : Posix
    , status : Status
    }


decoder : Decoder Request
decoder =
    D.map5 Request
        (D.field "id" (D.map RequestId D.int))
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)
        (D.field "date" Posix.decoder)
        (D.field "status" statusDecoder)


toValue : RequestId -> Value
toValue (RequestId id) =
    E.int id
