module Language.En exposing
    ( formatTimeInterval
    , monthToString
    , tokens
    , weekdayToString
    )

import Auth exposing (Error(..))
import Password exposing (Error(..))
import Time exposing (Month(..), Posix, Weekday(..))
import Tokens
    exposing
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


weekdayToString : Weekday -> String
weekdayToString weekday =
    case weekday of
        Mon ->
            "Monday"

        Tue ->
            "Tuesday"

        Wed ->
            "Wednesday"

        Thu ->
            "Thursday"

        Fri ->
            "Friday"

        Sat ->
            "Saturday"

        Sun ->
            "Sunday"


monthToString : Month -> String
monthToString month =
    case month of
        Jan ->
            "January"

        Feb ->
            "February"

        Mar ->
            "March"

        Apr ->
            "April"

        May ->
            "May"

        Jun ->
            "June"

        Jul ->
            "July"

        Aug ->
            "August"

        Sep ->
            "September"

        Oct ->
            "October"

        Nov ->
            "November"

        Dec ->
            "December"


tokens : Tokens
tokens =
    { landingTokens = landingTokens
    , loginTokens = loginTokens
    , homeTokens = homeTokens
    , createAccountTokens = createAccountTokens
    , emailVerificationTokens = emailVerificationTokens
    , forgotPasswordTokens = forgotPasswordTokens
    , resetPasswordTokens = resetPasswordTokens
    , titlesTokens = titlesTokens
    , emailErrorTokens = emailErrorTokens
    }


passwordErrorTokens : PasswordErrorTokens
passwordErrorTokens =
    { passwordMustBeAtLeast = \length -> "Password must be at least " ++ String.fromInt length ++ " characters long."
    , hashingError = "An error occured."
    }


authErrorTokens : AuthErrorTokens
authErrorTokens =
    { emailErrorTokens = emailErrorTokens
    , passwordErrorTokens = passwordErrorTokens
    }


createAccountErrorDescriptionTokens : CreateAccountErrorDescriptionTokens
createAccountErrorDescriptionTokens =
    { userAlreadyExists = "User already exists."
    , badRequest = "Bad request."
    , other = \_ -> "Unknown error."
    , authErrorTokens = authErrorTokens
    , accountDataErrorTokens = accountDataErrorTokens
    }


personDetailsTokens : PersonDetailsTokens
personDetailsTokens =
    { receivedRequestViewTokens = receivedRequestViewTokens
    , noContactInfo = "No contact info."
    , requested = "Requested"
    , add = "Add"
    }


receivedRequestViewTokens : ReceivedRequestViewTokens
receivedRequestViewTokens =
    { ignore = "Ignore"
    , accept = "Accept"
    , ignored = "Ignored"
    }


titlesTokens : TitlesTokens
titlesTokens =
    { corepertoire = "CoRépertoire"
    , createAccount = "Create account"
    , login = "Log in"
    , redirect = "..."
    , home = "CoRépertoire"
    , forgotPassword = "Forgot password"
    , emailVerification = "Email verification"
    , resetPassword = "Reset password"
    , onboarding = "Onboarding"
    , legal = "Legal"
    , termsOfUse = "Terms of Use"
    , form = "Form"
    }


landingTokens : LandingTokens
landingTokens =
    { logIn = "Log in"
    , createAnAccount = "Create an account"
    }


loginTokens : LoginTokens
loginTokens =
    { title = "CoRépertoire"
    , logIn = "Log in"
    , email = "Email"
    , password = "Password"
    , forgotPassword = "Forgot password?"
    , errors = loginErrorTokens
    }


loginErrorTokens : LoginErrorTokens
loginErrorTokens =
    { errorInvalidEmailOrPassword = "Error: invalid email or password."
    , errorEmailNotVerified = "Error: this email is not verified yet."
    , errorUnknown = "An unknown error occurred."
    , authErrorTokens = authErrorTokens
    }


homeTokens : HomeTokens
homeTokens =
    { profile = "Profile"
    , logOut = "Log out"
    , newContact = "New contact"
    , contacts = "Contacts"
    , sentRequest = "Sent requests"
    , receivedRequest = "Received requests"
    , contactsTokens = contactsTokens
    , contactDetailsTokens = contactDetailsTokens
    , sentRequestsTokens = sentRequestsTokens
    , receivedRequestsTokens = receivedRequestsTokens
    , profileTokens = profileTokens
    , deleteAccountTokens = deleteAccountTokens
    , search = "Search"
    , personDetailsTokens = personDetailsTokens
    , editProfileTokens = editProfileTokens
    , myInfos = "My infos"
    , formsTokens = formsTokens
    , formAnswerTokens = formAnswerTokens
    }


editProfileTokens : EditProfileTokens
editProfileTokens =
    { givenName = "First name"
    , familyName = "Last name"
    , email = "Email"
    , phoneNumber = "Phone number"
    , addressStreet = "Address street"
    , addressStreetLine2 = "Address street line 2"
    , postalCode = "Postal code"
    , city = "City"
    , country = "Country"
    , cancel = "Cancel"
    , save = "Save"
    }


createAccountTokens : CreateAccountTokens
createAccountTokens =
    { title = "CoRépertoire"
    , createYourAccount = "Create your CoRépertoire account"
    , givenName = "First name"
    , familyName = "Last name"
    , email = "Email"
    , password = "Password"
    , confirmYourPassword = "Confirm your password"
    , thisPasswordProtectsYourPersonnalData = "This password protects your personnal data. Please use at least 8 characters, preferably 12."
    , showPassword = "Show Password"
    , createAccount = "Create account"
    , creatingYourAccount = "Creating your account..."
    , accountSuccessfullyCreated = "Your account has been created successfully!"
    , weSentYouAConfirmationEmail = "We sent a confirmation email at "
    , pleaseCheckYourInboxAndConfirmYourEmail = "Please check your inbox and confirm your email."
    , seeYouSoon = "See you soon! 😉"
    , errorDescription = createAccountErrorDescriptionTokens
    , logInInstead = "Log in instead"
    }


resetPasswordTokens : ResetPasswordTokens
resetPasswordTokens =
    { resetYourPassword = "Reset your password"
    , password = "Password"
    , confirmYourPassword = "Confirm your password"
    , resetPassword = "Reset password"
    , yourPasswordHasBeenSuccessfullyReset = "Your password has been successfully reset."
    , logIn = "Log in"
    , passwordErrorTokens = passwordErrorTokens
    }


contactsTokens : ContactsTokens
contactsTokens =
    { name = "Name"
    , email = "Email"
    , phoneNumber = "Phone number"
    , noContacts = "No contacts."
    , address = "Address"
    }


emailVerificationTokens : EmailVerificationTokens
emailVerificationTokens =
    { yourEmailHasBeenSuccessfullyVerified = "Your email has been successfully verified."
    , logIn = "Log in"
    }


forgotPasswordTokens : ForgotPasswordTokens
forgotPasswordTokens =
    { resetYourPassword = "Reset your password"
    , email = "Email"
    , resetPassword = "Reset password"
    , resettingYourPassword = "Your password is being reset ..."
    , emailSent =
        "An email has been sent to reset your password. Please check your inbox."
    , errors = forgotPasswordErrorTokens
    }


forgotPasswordErrorTokens : ForgotPasswordErrorTokens
forgotPasswordErrorTokens =
    { email = emailErrorTokens
    , network = "Network error."
    }


contactDetailsTokens : ContactDetailsTokens
contactDetailsTokens =
    { emails = "Emails"
    , phoneNumbers = "Phone numbers"
    , addresses = "Addresses"
    }


sentRequestsTokens : SentRequestsTokens
sentRequestsTokens =
    { name = "Name"
    , requestDate = "Request date"
    , noSentRequests = "No sent requests."
    , formatTimeInterval = formatTimeInterval
    }


receivedRequestsTokens : ReceivedRequestsTokens
receivedRequestsTokens =
    { name = "Name"
    , receptionDate = "Reception date"
    , ignore = "Ignore"
    , accept = "Accept"
    , ignored = "Ignored"
    , accepted = "Accepted"
    , response = "Response"
    , noReceivedRequests = "No received requests."
    , formatTimeInterval = formatTimeInterval
    }


profileTokens : ProfileTokens
profileTokens =
    { deleteMyAccount = "Delete my account"
    , editMyAccount = "Edit my account"
    , youDoNotHaveAnyInformation = "You do not have any information"
    }


deleteAccountTokens : DeleteAccountTokens
deleteAccountTokens =
    { areYouAbsolutelySure = "Are you absolutely sure?"
    , pleaseEnterYourEmailAndPasswordToConfirm = "Please enter your email and password to confirm."
    , email = "Email"
    , password = "Password"
    , deleteMyAccount = "Delete my account"
    , authErrorTokens = authErrorTokens
    }


accountDataErrorTokens : AccountDataErrorTokens
accountDataErrorTokens =
    { givenNameIsEmpty = "First name must not be empty."
    , familyNameIsEmpty = "Last name must not be empty."
    , emailErrorTokens = emailErrorTokens
    , passwordErrorTokens = passwordErrorTokens
    , passwordsDoNotMatch = "Passwords do not match."
    }


emailErrorTokens : EmailErrorTokens
emailErrorTokens =
    "Invalid email."


formatTimeInterval : Posix -> Posix -> String
formatTimeInterval from to =
    let
        millis =
            abs <| Time.posixToMillis from - Time.posixToMillis to

        seconds =
            millis // 1000

        minutes =
            seconds // 60

        hours =
            minutes // 60

        days =
            hours // 24

        months =
            days // 30

        years =
            days // 365
    in
    if seconds < 30 then
        "just now"

    else if minutes < 1 then
        String.fromInt seconds ++ " seconds ago"

    else if minutes < 2 then
        "a minute ago"

    else if hours < 1 then
        String.fromInt minutes ++ " minutes ago"

    else if hours < 2 then
        "an hour ago"

    else if hours < 24 then
        String.fromInt hours ++ " hours ago"

    else if days < 2 then
        "yesterday"

    else if days < 30 then
        String.fromInt days ++ " days ago"

    else if months < 2 then
        "last month"

    else if days < 365 then
        String.fromInt months ++ " months ago"

    else if years < 2 then
        "last year"

    else
        String.fromInt years ++ " years ago"


formsTokens : FormsTokens
formsTokens =
    {}


formAnswerTokens : FormAnswerTokens
formAnswerTokens =
    { givenName = "First Name"
    , lastName = "Last Name"
    , street = "Address"
    , streetLine2 = "Address line 2"
    , postalCode = "Postal Code"
    , city = "City"
    , country = "Country"
    , formatFirstNames = \a b -> a ++ " and " ++ b
    , formatTimeInterval = formatTimeInterval
    }
