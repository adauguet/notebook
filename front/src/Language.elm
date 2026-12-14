module Language exposing (Language(..), tokens)

import Language.En as En
import Language.Fr as Fr
import Tokens exposing (Tokens)


type Language
    = EN
    | FR


tokens : Language -> Tokens
tokens language =
    case language of
        EN ->
            En.tokens

        FR ->
            Fr.tokens
