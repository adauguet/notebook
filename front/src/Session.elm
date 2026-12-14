module Session exposing (Session(..))

import CurrentUser exposing (CurrentUser)


type Session
    = In CurrentUser
    | Out
