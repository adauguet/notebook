module Language.En exposing
    ( createAccountErrorDescription
    , formatTimeInterval
    , monthToString
    , tokens
    , weekdayToString
    )

import CreateAccount.Error as CreateAccount
import Password
import Time exposing (Month(..), Weekday(..))
import Tokens
    exposing
        ( ContactDetailsTokens
        , ContactsTokens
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


formatTimeInterval : Int -> Int -> Int -> Int -> Int -> Int -> String
formatTimeInterval seconds minutes hours days months years =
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
    }


passwordErrorDescription : Password.Error -> String
passwordErrorDescription error =
    case error of
        Password.PasswordsDoNotMatch ->
            "Passwords do not match"

        Password.PasswordIsLessThan length ->
            "Password must be at least " ++ String.fromInt length ++ " characters long."


createAccountErrorDescription : CreateAccount.Error -> String
createAccountErrorDescription error =
    case error of
        CreateAccount.UserAlreadyExists ->
            "User already exists."

        CreateAccount.BadRequest ->
            "Bad request."

        CreateAccount.Other _ ->
            "Unknown error."

        CreateAccount.PasswordsDoNotMatch ->
            "Passwords do not match."

        CreateAccount.AuthIsInvalid e ->
            passwordErrorDescription e

        CreateAccount.AccountDataIdInvalid errors ->
            String.join "\n" errors


personDetailsTokens : PersonDetailsTokens
personDetailsTokens =
    { receivedRequestViewTokens = receivedRequestViewTokens
    , noContactInfo = "No contact info."
    , invited = "Invited"
    , connect = "Connect"
    }


receivedRequestViewTokens : ReceivedRequestViewTokens
receivedRequestViewTokens =
    { ignore = "Ignore"
    , accept = "Accept"
    , ignored = "Ignored"
    }


titlesTokens : TitlesTokens
titlesTokens =
    { notebook = "Notebook"
    , createAccount = "Create account"
    , login = "Log in"
    , redirect = "..."
    , home = "Notebook"
    , forgotPassword = "Forgot password"
    , emailVerification = "Email verification"
    , resetPassword = "Reset password"
    }


landingTokens : LandingTokens
landingTokens =
    { logIn = "Log in"
    , createAnAccount = "Create an account"
    }


loginTokens : LoginTokens
loginTokens =
    { title = "Notebook"
    , logIn = "Log in"
    , email = "Email"
    , password = "Password"
    , forgotPassword = "Forgot password?"
    , errorInvalidEmailOrPassword = "Error: invalid email or password."
    , errorEmailNotVerified = "Error: this email is not verified yet."
    , errorUnknown = "An unknown error occurred."
    , passwordErrorDescription = passwordErrorDescription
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
    }


editProfileTokens : EditProfileTokens
editProfileTokens =
    { firstName = "First name"
    , lastName = "Last name"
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
    { title = "Notebook"
    , createYourAccount = "Create your Notebook account"
    , firstName = "First name"
    , lastName = "Last name"
    , email = "Email"
    , password = "Password"
    , confirmYourPassword = "Confirm your password"
    , createAccount = "Create account"
    , creatingYourAccount = "Creating your account..."
    , weSentYouAConfirmationEmail = "We sent you a confirmation email."
    , pleaseCheckYourInboxAndConfirmYourEmail = "Please check your inbox and confirm your email."
    , passwordErrorDescription = passwordErrorDescription
    , createAccountErrorDescription = createAccountErrorDescription
    }


resetPasswordTokens : ResetPasswordTokens
resetPasswordTokens =
    { resetYourPassword = "Reset your password"
    , password = "Password"
    , confirmYourPassword = "Confirm your password"
    , resetPassword = "Reset password"
    , yourPasswordHasBeenSuccessfullyReset = "Your password has been successfully reset."
    , logIn = "Log in"
    , passwordErrorDescription = passwordErrorDescription
    }


contactsTokens : ContactsTokens
contactsTokens =
    { name = "Name"
    , email = "Email"
    , phoneNumber = "Phone number"
    , noContacts = "No contacts."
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
    , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox =
        "An email has been sent to reset your password. Please check your inbox."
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
    , passwordErrorDescription = passwordErrorDescription
    }
