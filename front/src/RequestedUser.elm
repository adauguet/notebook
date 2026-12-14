module RequestedUser exposing (RequestedUser, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import UserId exposing (UserId)


type alias RequestedUser =
    { id : UserId
    , givenName : String
    , familyName : String
    , sentAt : Posix
    , avatarURL : Maybe String
    }


decoder : Decoder RequestedUser
decoder =
    D.succeed RequestedUser
        |> DP.required "id" UserId.decoder
        |> DP.required "given_name" D.string
        |> DP.required "family_name" D.string
        |> DP.required "sent_at" Posix.decoder
        |> DP.required "avatar_url" D.maybeString
