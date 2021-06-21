module Tokens exposing
    ( AccountDataErrorTokens
    , AuthErrorTokens
    , ContactDetailsTokens
    , ContactsTokens
    , CreateAccountErrorDescriptionTokens
    , CreateAccountTokens
    , DeleteAccountTokens
    , EditProfileTokens
    , EmailErrorTokens
    , EmailVerificationTokens
    , ForgotPasswordErrorTokens
    , ForgotPasswordTokens
    , FormAnswerTokens
    , FormsTokens
    , HomeTokens
    , LandingTokens
    , LoginErrorTokens
    , LoginTokens
    , PasswordErrorTokens
    , PersonDetailsTokens
    , ProfileTokens
    , ReceivedRequestViewTokens
    , ReceivedRequestsTokens
    , ResetPasswordTokens
    , SentRequestsTokens
    , TitlesTokens
    , Tokens
    )

import Http
import Time exposing (Posix)


type alias Tokens =
    { landingTokens : LandingTokens
    , loginTokens : LoginTokens
    , homeTokens : HomeTokens
    , createAccountTokens : CreateAccountTokens
    , emailVerificationTokens : EmailVerificationTokens
    , forgotPasswordTokens : ForgotPasswordTokens
    , resetPasswordTokens : ResetPasswordTokens
    , titlesTokens : TitlesTokens
    , emailErrorTokens : EmailErrorTokens
    }


type alias TitlesTokens =
    { corepertoire : String
    , createAccount : String
    , login : String
    , redirect : String
    , home : String
    , forgotPassword : String
    , emailVerification : String
    , resetPassword : String
    , onboarding : String
    , legal : String
    , termsOfUse : String
    , form : String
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
    , errors : LoginErrorTokens
    }


type alias LoginErrorTokens =
    { errorInvalidEmailOrPassword : String
    , errorEmailNotVerified : String
    , errorUnknown : String
    , authErrorTokens : AuthErrorTokens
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
    , myInfos : String
    , formsTokens : FormsTokens
    , formAnswerTokens : FormAnswerTokens
    }


type alias ContactsTokens =
    { name : String
    , email : String
    , phoneNumber : String
    , noContacts : String
    , address : String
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
    , formatTimeInterval : Posix -> Posix -> String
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
    , formatTimeInterval : Posix -> Posix -> String
    }


type alias ProfileTokens =
    { deleteMyAccount : String
    , editMyAccount : String
    , youDoNotHaveAnyInformation : String
    }


type alias EditProfileTokens =
    { givenName : String
    , familyName : String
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
    , authErrorTokens : AuthErrorTokens
    }


type alias CreateAccountTokens =
    { title : String
    , createYourAccount : String
    , givenName : String
    , familyName : String
    , email : String
    , password : String
    , confirmYourPassword : String
    , thisPasswordProtectsYourPersonnalData : String
    , showPassword : String
    , createAccount : String
    , creatingYourAccount : String
    , accountSuccessfullyCreated : String
    , weSentYouAConfirmationEmail : String
    , pleaseCheckYourInboxAndConfirmYourEmail : String
    , seeYouSoon : String
    , errorDescription : CreateAccountErrorDescriptionTokens
    , logInInstead : String
    }


type alias CreateAccountErrorDescriptionTokens =
    { userAlreadyExists : String
    , badRequest : String
    , other : Http.Error -> String
    , authErrorTokens : AuthErrorTokens
    , accountDataErrorTokens : AccountDataErrorTokens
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
    , emailSent : String
    , errors : ForgotPasswordErrorTokens
    }


type alias ForgotPasswordErrorTokens =
    { email : EmailErrorTokens
    , network : String
    }


type alias ResetPasswordTokens =
    { resetYourPassword : String
    , password : String
    , confirmYourPassword : String
    , resetPassword : String
    , yourPasswordHasBeenSuccessfullyReset : String
    , logIn : String
    , passwordErrorTokens : PasswordErrorTokens
    }


type alias PersonDetailsTokens =
    { receivedRequestViewTokens : ReceivedRequestViewTokens
    , noContactInfo : String
    , requested : String
    , add : String
    }


type alias ReceivedRequestViewTokens =
    { ignore : String
    , accept : String
    , ignored : String
    }


type alias PasswordErrorTokens =
    { passwordMustBeAtLeast : Int -> String
    , hashingError : String
    }


type alias AuthErrorTokens =
    { emailErrorTokens : EmailErrorTokens
    , passwordErrorTokens : PasswordErrorTokens
    }


type alias AccountDataErrorTokens =
    { givenNameIsEmpty : String
    , familyNameIsEmpty : String
    , emailErrorTokens : EmailErrorTokens
    , passwordErrorTokens : PasswordErrorTokens
    , passwordsDoNotMatch : String
    }


type alias EmailErrorTokens =
    String


type alias FormsTokens =
    {}


type alias FormAnswerTokens =
    { givenName : String
    , lastName : String
    , street : String
    , streetLine2 : String
    , postalCode : String
    , city : String
    , country : String
    , formatFirstNames : String -> String -> String
    , formatTimeInterval : Posix -> Posix -> String
    }
