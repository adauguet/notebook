module Request exposing (Request(..), decoder)

import Json.Decode as D exposing (Decoder)
import Request.ReceivedRequest as ReceivedRequest exposing (ReceivedRequest)
import Request.SentRequest as SentRequest exposing (SentRequest)


type Request
    = Received ReceivedRequest
    | Sent SentRequest


decoder : Decoder Request
decoder =
    D.oneOf
        [ D.map Received ReceivedRequest.decoder
        , D.map Sent SentRequest.decoder
        ]
