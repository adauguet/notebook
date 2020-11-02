module Session exposing (Session(..))

import User exposing (User)


type Session
    = In User
    | Out
