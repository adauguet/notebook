module Form exposing (Form, decoder, link)

import FormId exposing (FormId)
import Json.Decode as D exposing (Decoder)
import Json.Decode.Pipeline as DP
import Origin exposing (Origin)
import UUID exposing (UUID)
import Url.Builder exposing (crossOrigin)
import User exposing (User)


type alias Form =
    { id : FormId
    , uuid : UUID
    , owner : User
    , title : String
    , message : String
    , count : Int
    }


decoder : Decoder Form
decoder =
    D.succeed Form
        |> DP.required "id" (D.map FormId.make D.int)
        |> DP.required "uuid" UUID.jsonDecoder
        |> DP.required "owner" User.decoder
        |> DP.required "title" D.string
        |> DP.required "message" D.string
        |> DP.required "count" D.int


link : Form -> Origin -> String
link form origin =
    crossOrigin (Origin.raw origin) [ "form", UUID.toString form.uuid ] []
