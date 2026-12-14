module Url.Parser.Extra exposing (uuid)

import UUID exposing (UUID)
import Url.Parser exposing (Parser, custom)


uuid : Parser (UUID -> a) a
uuid =
    custom "UUID" <| Result.toMaybe << UUID.fromString
