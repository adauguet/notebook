module User exposing (User, decoder, encode, new)

import Json.Decode as D exposing (Decoder)
import Json.Encode as E exposing (Value)


type alias User =
    { firstName : String
    , lastName : String
    }


decoder : Decoder User
decoder =
    D.map2 User
        (D.field "first_name" D.string)
        (D.field "last_name" D.string)


new : String -> String -> Maybe User
new firstName lastName =
    case ( firstName, lastName ) of
        ( "", _ ) ->
            Nothing

        ( _, "" ) ->
            Nothing

        ( f, l ) ->
            Just <| User f l


encode : User -> Value
encode user =
    E.object
        [ ( "first_name", E.string user.firstName )
        , ( "last_name", E.string user.lastName )
        ]
