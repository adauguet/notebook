module Basics.String.Extra exposing (isNotEmpty)

import String exposing (isEmpty)


isNotEmpty : String -> Bool
isNotEmpty =
    not << isEmpty
