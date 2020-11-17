module Tokens exposing
    ( ContactDetailsTokens
    , ContactsTokens
    , CreateAccountTokens
    , DeleteAccountTokens
    , ForgotPasswordTokens
    , HomeTokens
    , LandingTokens
    , LoginTokens
    , ProfileTokens
    , ReceivedRequestsTokens
    , ResetPasswordTokens
    , SearchTokens
    , SentRequestsTokens
    , TitlesTokens
    , Tokens
    )


type alias Tokens =
    { landing : LandingTokens
    , login : LoginTokens
    , home : HomeTokens
    , createAccount : CreateAccountTokens
    , emailVerification : EmailVerificationTokens
    , forgotPassword : ForgotPasswordTokens
    , resetPassword : ResetPasswordTokens
    , titles : TitlesTokens
    }


type alias TitlesTokens =
    { notebook : String
    , createAccount : String
    , login : String
    , redirect : String
    , home : String
    , forgotPassword : String
    , emailVerification : String
    , resetPassword : String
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
    , profileTokens : ProfileTokens
    , deleteAccountTokens : DeleteAccountTokens
    , searchTokens : SearchTokens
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


type alias ProfileTokens =
    { firstName : String
    , lastName : String
    , emails : String
    , email : String
    , phoneNumbers : String
    , phoneNumber : String
    , addresses : String
    , addressStreet : String
    , addressStreetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    , cancel : String
    , save : String
    , deleteMyAccount : String
    }


type alias DeleteAccountTokens =
    { areYouAbsolutelySure : String
    , pleaseEnterYourEmailAndPasswordToConfirm : String
    , email : String
    , password : String
    , deleteMyAccount : String
    }


type alias CreateAccountTokens =
    { createYourAccount : String
    , firstName : String
    , lastName : String
    , email : String
    , password : String
    , confirmYourPassword : String
    , createAccount : String
    , creatingYourAccount : String
    , weSentYouAConfirmationEmail : String
    , pleaseCheckYourInboxAndConfirmYourEmail : String
    }


type alias EmailVerificationTokens =
    { yourEmailHasBeenSuccessfullyVerified : String
    , logIn : String
    }


type alias ForgotPasswordTokens =
    { resetYourPassword : String
    , email : String
    , resetPassword : String
    , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox : String
    }


type alias ResetPasswordTokens =
    { resetYourPassword : String
    , password : String
    , confirmYourPassword : String
    , resetPassword : String
    , yourPasswordHasBeenSuccessfullyReset : String
    , logIn : String
    }


type alias SearchTokens =
    { results : Int -> String
    , asked : String
    , connected : String
    , deny : String
    , accept : String
    , denied : String
    , ask : String
    }
