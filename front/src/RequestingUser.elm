module RequestingUser exposing
    ( RequestingUser
    , Response(..)
    , decoder
    )

import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import Posix
import Time exposing (Posix)
import UserId exposing (UserId)


type alias RequestingUser =
    { id : UserId
    , givenName : String
    , familyName : String
    , receivedAt : Posix
    , avatarURL : Maybe String
    , mResponse : Maybe Response
    }


type Response
    = Ignored
    | Accepted


decoder : Decoder RequestingUser
decoder =
    D.succeed RequestingUser
        |> DP.required "id" UserId.decoder
        |> DP.required "given_name" D.string
        |> DP.required "family_name" D.string
        |> DP.required "received_at" Posix.decoder
        |> DP.required "avatar_url" D.maybeString
        |> DP.hardcoded Nothing
