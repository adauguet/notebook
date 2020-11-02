module AccountData exposing (AccountData, encode, make)

import Email_ as Email exposing (Email)
import FirstName exposing (FirstName)
import Json.Encode as E exposing (Value)
import LastName exposing (LastName)
import Password exposing (Password)
import Validate exposing (with)


type alias AccountData =
    { firstName : FirstName
    , lastName : LastName
    , email : Email
    , password : Password
    }


make : String -> String -> String -> String -> Result (List String) AccountData
make firstName lastName email password =
    Ok AccountData
        |> with (FirstName.make firstName)
        |> with (LastName.make lastName)
        |> with (Email.make email)
        |> with (Password.make password)


encode : AccountData -> Value
encode data =
    E.object
        [ ( "first_name", FirstName.encode data.firstName )
        , ( "last_name", LastName.encode data.lastName )
        , ( "email", Email.encode data.email )
        , ( "password", Password.encode data.password )
        ]
