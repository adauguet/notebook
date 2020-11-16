module Language.Fr exposing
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
            "Lundi"

        Tue ->
            "Mardi"

        Wed ->
            "Mercredi"

        Thu ->
            "Jeudi"

        Fri ->
            "Vendredi"

        Sat ->
            "Samedi"

        Sun ->
            "Dimanche"


monthToString : Month -> String
monthToString month =
    case month of
        Jan ->
            "Janvier"

        Feb ->
            "Février"

        Mar ->
            "Mars"

        Apr ->
            "Avril"

        May ->
            "Mai"

        Jun ->
            "Juin"

        Jul ->
            "Juillet"

        Aug ->
            "Août"

        Sep ->
            "Septembre"

        Oct ->
            "Octobre"

        Nov ->
            "Novembre"

        Dec ->
            "Décembre"


formatTimeInterval : Int -> Int -> Int -> Int -> Int -> Int -> String
formatTimeInterval seconds minutes hours days months years =
    if seconds < 30 then
        "à l'instant"

    else if minutes < 1 then
        "il y a " ++ String.fromInt seconds ++ " secondes"

    else if minutes < 2 then
        "il y a une minute"

    else if hours < 1 then
        "il y a " ++ String.fromInt minutes ++ " minutes"

    else if hours < 2 then
        "il y a une heure"

    else if hours < 24 then
        "il y a " ++ String.fromInt hours ++ " heures"

    else if days < 2 then
        "hier"

    else if days < 30 then
        "il y a " ++ String.fromInt days ++ " jours"

    else if months < 2 then
        "le mois dernier"

    else if days < 365 then
        "il y a " ++ String.fromInt months ++ " mois"

    else if years < 2 then
        "l'année dernière"

    else
        "il y a " ++ String.fromInt years ++ " ans"


tokens : Tokens
tokens =
    { landing =
        { logIn = "Se connecter"
        , createAnAccount = "Créer un compte"
        }
    , login =
        { logIn = "Se connecter"
        , email = "Email"
        , password = "Mot de passe"
        , forgotPassword = "Mot de passe oublié ?"
        , errorInvalidEmailOrPassword = "Erreur: email ou mot de passe invalide."
        , errorEmailNotVerified = "Erreur : cet email n'est pas encore vérifié."
        , errorUnknown = "Erreur inconnue."
        }
    , home =
        { profile = "Profil"
        , logOut = "Se déconnecter"
        , newContact = "Nouveau contact"
        , contacts = "Contacts"
        , requestSent = "Requêtes envoyées"
        , requestReceived = "Requêtes reçues"
        , contactsTokens =
            { name = "Nom"
            , email = "Email"
            , phoneNumber = "Numéro de téléphone"
            }
        , contactDetailsTokens =
            { emails = "Emails"
            , phoneNumbers = "Numéros"
            , addresses = "Addresses"
            }
        , sentRequestsTokens =
            { name = "Nom"
            , requestDate = "Requête envoyée"
            }
        , receivedRequestsTokens =
            { name = "Nom"
            , receptionDate = "Requête reçue"
            , deny = "Ignorer"
            , accept = "Accepter"
            , denied = "Ignorée"
            , accepted = "Acceptée"
            }
        }
    }
