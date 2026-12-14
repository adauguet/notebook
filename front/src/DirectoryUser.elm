module DirectoryUser exposing (DirectoryUser, Status(..), decoder)

import Contact exposing (Contact)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import Posix
import ReceivedRequest
import User exposing (User)
import UserId exposing (UserId)


type alias DirectoryUser =
    { id : UserId
    , givenName : String
    , familyName : String
    , status : Status
    , avatarURL : Maybe String
    }


decoder : Decoder DirectoryUser
decoder =
    D.succeed DirectoryUser
        |> DP.required "id" UserId.decoder
        |> DP.required "given_name" D.string
        |> DP.required "family_name" D.string
        |> DP.custom statusDecoder
        |> DP.required "avatar_url" D.maybeString


type Status
    = User
    | RequestedUser
    | RequestingUser
    | Contact
    | Ignored


statusDecoder : Decoder Status
statusDecoder =
    D.oneOf
        [ D.map (Just >> (\_ -> RequestedUser)) <| D.at [ "sent_request", "sent_at" ] Posix.decoder
        , D.map (Just >> (\_ -> RequestingUser)) <| D.field "received_request" ReceivedRequest.decoder
        , D.map (Just >> (\_ -> Contact)) <| D.field "since" Posix.decoder
        , D.succeed User
        ]
