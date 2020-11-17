module Language.En exposing
    ( formatTimeInterval
    , monthToString
    , tokens
    , weekdayToString
    )

import Time exposing (Month(..), Weekday(..))
import Tokens exposing (Tokens)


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
    { landing =
        { logIn = "Log in"
        , createAnAccount = "Create an account"
        }
    , login =
        { logIn = "Log in"
        , email = "Email"
        , password = "Password"
        , forgotPassword = "Forgot password?"
        , errorInvalidEmailOrPassword = "Error: invalid email or password."
        , errorEmailNotVerified = "Error: this email is not verified yet."
        , errorUnknown = "An unknown error occurred."
        }
    , home =
        { profile = "Profile"
        , logOut = "Log out"
        , newContact = "New contact"
        , contacts = "Contacts"
        , requestSent = "Sent requests"
        , requestReceived = "Received requests"
        , contactsTokens =
            { name = "Name"
            , email = "Email"
            , phoneNumber = "Phone number"
            }
        , contactDetailsTokens =
            { emails = "Emails"
            , phoneNumbers = "Phone numbers"
            , addresses = "Addresses"
            }
        , sentRequestsTokens =
            { name = "Name"
            , requestDate = "Request date"
            }
        , receivedRequestsTokens =
            { name = "Name"
            , receptionDate = "Reception date"
            , deny = "Deny"
            , accept = "Accept"
            , denied = "Denied"
            , accepted = "Accepted"
            }
        , profileTokens =
            { firstName = "First name"
            , lastName = "Last name"
            , emails = "Emails"
            , email = "Email"
            , phoneNumbers = "Phone numbers"
            , phoneNumber = "Phone number"
            , addresses = "Addresses"
            , addressStreet = "Address street"
            , addressStreetLine2 = "Address street line 2"
            , postalCode = "Postal code"
            , city = "City"
            , country = "Country"
            , cancel = "Cancel"
            , save = "Save"
            , deleteMyAccount = "Delete my account"
            }
        , deleteAccountTokens =
            { areYouAbsolutelySure = "Are you absolutely sure?"
            , pleaseEnterYourEmailAndPasswordToConfirm = "Please enter your email and password to confirm."
            , email = "Email"
            , password = "Password"
            , deleteMyAccount = "Delete my account"
            }
        , searchTokens =
            { results = \count -> "Results (" ++ String.fromInt count ++ ")"
            , asked = "Asked"
            , connected = "Connected"
            , deny = "Deny"
            , accept = "Accept"
            , denied = "Denied"
            , ask = "Ask"
            }
        }
    , createAccount =
        { createYourAccount = "Create your account"
        , firstName = "First name"
        , lastName = "Last name"
        , email = "Email"
        , password = "Password"
        , confirmYourPassword = "Confirm your password"
        , createAccount = "Create account"
        , creatingYourAccount = "Creating your account..."
        , weSentYouAConfirmationEmail = "We sent you a confirmation email."
        , pleaseCheckYourInboxAndConfirmYourEmail = "Please check your inbox and confirm your email."
        }
    , emailVerification =
        { yourEmailHasBeenSuccessfullyVerified = "Your email has been successfully verified."
        , logIn = "Log in"
        }
    , forgotPassword =
        { resetYourPassword = "Reset your password"
        , email = "Email"
        , resetPassword = "Reset password"
        , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox =
            "An email has been sent to reset your password. Please check your inbox."
        }
    , resetPassword =
        { resetYourPassword = "Reset your password"
        , password = "Password"
        , confirmYourPassword = "Confirm your password"
        , resetPassword = "Reset password"
        , yourPasswordHasBeenSuccessfullyReset = "Your password has been successfully reset."
        , logIn = "Log in"
        }
    , titles =
        { notebook = "Notebook"
        , createAccount = "Create account"
        , login = "Log in"
        , redirect = "..."
        , home = "Notebook"
        , forgotPassword = "Forgot password"
        , emailVerification = "Email verification"
        , resetPassword = "Reset password"
        }
    }
