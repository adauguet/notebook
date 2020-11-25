module CreateAccount.Error exposing (Error(..))

import Http
import Password


type Error
    = UserAlreadyExists
    | BadRequest
    | Other Http.Error
    | PasswordsDoNotMatch
    | AuthIsInvalid Password.Error
    | AccountDataIdInvalid (List String)
