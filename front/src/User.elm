module User exposing (User, decoder)

import Json.Decode as D exposing (Decoder)
import Json.Decode.Extra as D
import Json.Decode.Pipeline as DP
import Url exposing (Url)
import UserId exposing (UserId)


type alias User =
    { id : UserId
    , prefix : Maybe String
    , givenName : String
    , middleName : Maybe String
    , familyName : String
    , previousFamilyName : Maybe String
    , suffix : Maybe String
    , avatarURL : Maybe Url
    }


decoder : Decoder User
decoder =
    D.succeed User
        |> DP.required "id" UserId.decoder
        |> DP.required "prefix" D.maybeString
        |> DP.required "given_name" D.string
        |> DP.required "middle_name" D.maybeString
        |> DP.required "family_name" D.string
        |> DP.required "previous_family_name" D.maybeString
        |> DP.required "suffix" D.maybeString
        |> DP.required "avatar_url" (D.maybe D.url)
