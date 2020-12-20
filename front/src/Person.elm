module Person exposing (Person(..), ReceivedInvite, decoder)

import InvitedUser exposing (InvitedUser)
import InvitingUser exposing (InvitingUser)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import User exposing (User)
import UserDetails exposing (UserDetails)
import UserId exposing (UserId)


type Person
    = User User
    | Contact UserDetails
    | InvitedUser InvitedUser
    | InvitingUser ReceivedInvite


decoder : Decoder Person
decoder =
    D.oneOf
        [ D.map InvitingUser receivedInviteDecoder
        , D.map InvitedUser InvitedUser.decoder
        , D.map Contact UserDetails.decoder
        , D.map User User.decoder
        ]


type alias ReceivedInvite =
    { id : UserId
    , firstName : String
    , lastName : String
    , receivedAt : Posix
    , ignoredAt : Maybe Posix
    }


receivedInviteDecoder : Decoder ReceivedInvite
receivedInviteDecoder =
    D.succeed ReceivedInvite
        |> DP.required "id" UserId.decoder
        |> DP.required "first_name" D.string
        |> DP.required "last_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.required "denied_at" (D.maybe Posix.decoder)
