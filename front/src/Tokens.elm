module Tokens exposing
    ( ContactDetailsTokens
    , ContactsTokens
    , CreateAccountErrorDescriptionTokens
    , CreateAccountTokens
    , DeleteAccountTokens
    , EditProfileTokens
    , EmailVerificationTokens
    , ForgotPasswordTokens
    , HomeTokens
    , LandingTokens
    , LoginTokens
    , PersonDetailsTokens
    , ProfileTokens
    , ReceivedRequestViewTokens
    , ReceivedRequestsTokens
    , ResetPasswordTokens
    , SentRequestsTokens
    , TitlesTokens
    , Tokens
    )

import Auth
import Http


type alias Tokens =
    { landingTokens : LandingTokens
    , loginTokens : LoginTokens
    , homeTokens : HomeTokens
    , createAccountTokens : CreateAccountTokens
    , emailVerificationTokens : EmailVerificationTokens
    , forgotPasswordTokens : ForgotPasswordTokens
    , resetPasswordTokens : ResetPasswordTokens
    , titlesTokens : TitlesTokens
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
    { title : String
    , logIn : String
    , email : String
    , password : String
    , forgotPassword : String
    , errorInvalidEmailOrPassword : String
    , errorEmailNotVerified : String
    , errorUnknown : String
    , authErrorDescription : Auth.Error -> String
    }


type alias HomeTokens =
    { profile : String
    , logOut : String
    , newContact : String
    , contacts : String
    , sentRequest : String
    , receivedRequest : String
    , contactsTokens : ContactsTokens
    , contactDetailsTokens : ContactDetailsTokens
    , sentRequestsTokens : SentRequestsTokens
    , receivedRequestsTokens : ReceivedRequestsTokens
    , profileTokens : ProfileTokens
    , editProfileTokens : EditProfileTokens
    , deleteAccountTokens : DeleteAccountTokens
    , search : String
    , personDetailsTokens : PersonDetailsTokens
    }


type alias ContactsTokens =
    { name : String
    , email : String
    , phoneNumber : String
    , noContacts : String
    }


type alias ContactDetailsTokens =
    { emails : String
    , phoneNumbers : String
    , addresses : String
    }


type alias SentRequestsTokens =
    { name : String
    , requestDate : String
    , noSentRequests : String
    }


type alias ReceivedRequestsTokens =
    { name : String
    , receptionDate : String
    , ignore : String
    , accept : String
    , ignored : String
    , accepted : String
    , response : String
    , noReceivedRequests : String
    }


type alias ProfileTokens =
    { deleteMyAccount : String
    , editMyAccount : String
    , youDoNotHaveAnyInformation : String
    }


type alias EditProfileTokens =
    { firstName : String
    , lastName : String
    , email : String
    , phoneNumber : String
    , addressStreet : String
    , addressStreetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    , cancel : String
    , save : String
    }


type alias DeleteAccountTokens =
    { areYouAbsolutelySure : String
    , pleaseEnterYourEmailAndPasswordToConfirm : String
    , email : String
    , password : String
    , deleteMyAccount : String
    , authErrorDescription : Auth.Error -> String
    }


type alias CreateAccountTokens =
    { title : String
    , createYourAccount : String
    , firstName : String
    , lastName : String
    , email : String
    , password : String
    , confirmYourPassword : String
    , createAccount : String
    , creatingYourAccount : String
    , weSentYouAConfirmationEmail : String
    , pleaseCheckYourInboxAndConfirmYourEmail : String
    , authErrorDescription : Auth.Error -> String
    , errorDescription : CreateAccountErrorDescriptionTokens
    }


type alias CreateAccountErrorDescriptionTokens =
    { userAlreadyExists : String
    , badRequest : String
    , other : Http.Error -> String
    , authIsInvalid : Auth.Error -> String
    , accountDataIsInvalid : List String -> String
    }


type alias EmailVerificationTokens =
    { yourEmailHasBeenSuccessfullyVerified : String
    , logIn : String
    }


type alias ForgotPasswordTokens =
    { resetYourPassword : String
    , email : String
    , resetPassword : String
    , resettingYourPassword : String
    , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox : String
    }


type alias ResetPasswordTokens =
    { resetYourPassword : String
    , password : String
    , confirmYourPassword : String
    , resetPassword : String
    , yourPasswordHasBeenSuccessfullyReset : String
    , logIn : String
    , authErrorDescription : Auth.Error -> String
    }


type alias PersonDetailsTokens =
    { receivedRequestViewTokens : ReceivedRequestViewTokens
    , noContactInfo : String
    , invited : String
    , connect : String
    }


type alias ReceivedRequestViewTokens =
    { ignore : String
    , accept : String
    , ignored : String
    }
