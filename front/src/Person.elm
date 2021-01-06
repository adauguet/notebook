module Person exposing (Person(..), ReceivedRequest, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import RequestedUser exposing (RequestedUser)
import Time exposing (Posix)
import User exposing (User)
import UserDetails exposing (UserDetails)
import UserId exposing (UserId)


type Person
    = User User
    | Contact UserDetails
    | RequestedUser RequestedUser
    | RequestingUser ReceivedRequest


decoder : Decoder Person
decoder =
    D.oneOf
        [ D.map RequestingUser receivedRequestDecoder
        , D.map RequestedUser RequestedUser.decoder
        , D.map Contact UserDetails.decoder
        , D.map User User.decoder
        ]


type alias ReceivedRequest =
    { id : UserId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


receivedRequestDecoder : Decoder ReceivedRequest
receivedRequestDecoder =
    D.succeed ReceivedRequest
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.required "denied_at" (D.maybe Posix.decoder)
