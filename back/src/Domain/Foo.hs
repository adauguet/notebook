module Domain.Foo where

import ClassyPrelude

data Request
  = RequestSent SentRequest
  | RequestReceived ReceivedRequest
  | Accepted

data SentRequest = SentRequest
  { sentRequestId :: Int,
    sentRequestRecipientId :: Int,
    sentRequestSentAt :: UTCTime,
    sentRequestAcceptedAt :: Maybe UTCTime
  }

data ReceivedRequest = ReceivedRequest
  { receivedRequestId :: Int,
    receivedRequestSenderId :: Int,
    receivedRequestReceivedAt :: UTCTime,
    receivedRequestDeniedAt :: Maybe UTCTime,
    receivedRequestAcceptedAt :: Maybe UTCTime
  }