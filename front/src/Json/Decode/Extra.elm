module Json.Decode.Extra exposing (maybeString, url)

import Json.Decode as D exposing (Decoder)
import Url exposing (Url)


maybeString : Decoder (Maybe String)
maybeString =
    D.maybe D.string


url : Decoder Url
url =
    D.string
        |> D.andThen
            (\string ->
                case Url.fromString string of
                    Just url_ ->
                        D.succeed url_

                    Nothing ->
                        D.fail "could not decode json url"
            )
