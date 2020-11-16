module Tokens exposing
    ( ContactDetailsTokens
    , ContactsTokens
    , HomeTokens
    , LandingTokens
    , LoginTokens
    , ReceivedRequestsTokens
    , SentRequestsTokens
    , Tokens
    )


type alias Tokens =
    { landing : LandingTokens
    , login : LoginTokens
    , home : HomeTokens
    }


type alias LandingTokens =
    { logIn : String
    , createAnAccount : String
    }


type alias LoginTokens =
    { logIn : String
    , email : String
    , password : String
    , forgotPassword : String
    , errorInvalidEmailOrPassword : String
    , errorEmailNotVerified : String
    , errorUnknown : String
    }


type alias HomeTokens =
    { profile : String
    , logOut : String
    , newContact : String
    , contacts : String
    , requestSent : String
    , requestReceived : String
    , contactsTokens : ContactsTokens
    , contactDetailsTokens : ContactDetailsTokens
    , sentRequestsTokens : SentRequestsTokens
    , receivedRequestsTokens : ReceivedRequestsTokens
    }


type alias ContactsTokens =
    { name : String
    , email : String
    , phoneNumber : String
    }


type alias ContactDetailsTokens =
    { emails : String
    , phoneNumbers : String
    , addresses : String
    }


type alias SentRequestsTokens =
    { name : String
    , requestDate : String
    }


type alias ReceivedRequestsTokens =
    { name : String
    , receptionDate : String
    , deny : String
    , accept : String
    , denied : String
    , accepted : String
    }
