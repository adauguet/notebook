module Person exposing (Person(..), ReceivedRequest, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import ReceivedRequest exposing (ReceivedRequestId, receivedRequestIdDecoder)
import SentRequest exposing (SentRequest)
import Time exposing (Posix)
import User exposing (User)
import UserDetails exposing (UserDetails)


type Person
    = User User
    | Contact UserDetails
    | AskedUser SentRequest
    | AskingUser ReceivedRequest


decoder : Decoder Person
decoder =
    D.oneOf
        [ D.map AskingUser receivedRequestDecoder
        , D.map AskedUser SentRequest.decoder
        , D.map Contact UserDetails.decoder
        , D.map User User.decoder
        ]


type alias ReceivedRequest =
    { id : ReceivedRequestId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


receivedRequestDecoder : Decoder ReceivedRequest
receivedRequestDecoder =
    D.succeed ReceivedRequest
        |> DP.required "id" receivedRequestIdDecoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.required "denied_at" (D.maybe Posix.decoder)
