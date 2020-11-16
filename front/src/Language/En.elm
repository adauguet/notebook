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
        }
    }
