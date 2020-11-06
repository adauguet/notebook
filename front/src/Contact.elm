module Contact exposing (Contact, decoder)

import Email_ as Email exposing (Email)
import Json.Decode as D exposing (Decoder)


type alias Contact =
    { firstName : String
    , lastName : String
    , email : Email
    }


decoder : Decoder Contact
decoder =
    D.map3 Contact
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)
        (D.field "email" Email.decoder)
