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
        , profileTokens =
            { firstName = "Prénom"
            , lastName = "Nom"
            , emails = "Emails"
            , email = "Email"
            , phoneNumbers = "Numéros de téléphone"
            , phoneNumber = "Numéro de téléphone"
            , addresses = "Addresses"
            , addressStreet = "Addresse"
            , addressStreetLine2 = "Addresse ligne 2"
            , postalCode = "Code postal"
            , city = "Ville"
            , country = "Pays"
            , cancel = "Annuler"
            , save = "Enregistrer"
            , deleteMyAccount = "Supprimer mon compte"
            }
        , deleteAccountTokens =
            { areYouAbsolutelySure = "Êtes vous absolument sûr?"
            , pleaseEnterYourEmailAndPasswordToConfirm = "Merci d'entrer votre email et votre mot de passe pour confirmer."
            , email = "Email"
            , password = "Mot de passe"
            , deleteMyAccount = "Supprimer mon compte"
            }
        , searchTokens =
            { results = \count -> "Résultats (" ++ String.fromInt count ++ ")"
            , asked = "Invitée"
            , connected = "Connecté"
            , deny = "Ignorer"
            , accept = "Acceptée"
            , denied = "Ignorée"
            , ask = "Inviter"
            }
        }
    , createAccount =
        { createYourAccount = "Créer un compte"
        , firstName = "Prénom"
        , lastName = "Nom"
        , email = "Email"
        , password = "Mot de passe"
        , confirmYourPassword = "Confirmer le mot de passe"
        , createAccount = "Créer un compte"
        , creatingYourAccount = "Création de votre compte..."
        , weSentYouAConfirmationEmail = "Nous vous avons envoyé un email de confirmation."
        , pleaseCheckYourInboxAndConfirmYourEmail = "Merci de vérifier votre boîte mail et de confirmer votre email."
        }
    , emailVerification =
        { yourEmailHasBeenSuccessfullyVerified = "Votre email a été vérifié."
        , logIn = "Se connecter"
        }
    , forgotPassword =
        { resetYourPassword = "Réinitialiser mon mot de passe"
        , email = "Email"
        , resetPassword = "Réinitialiser"
        , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox =
            "Un email vous a été envoyé pour réinitialiser votre mot de passe. Merci de vérifier votre boîte mail."
        }
    , resetPassword =
        { resetYourPassword = "Réinitialisation du mot de passe"
        , password = "Nouveau mot de passe"
        , confirmYourPassword = "Confirmation du nouveau mot de passe"
        , resetPassword = "Réinitialiser mon mot de passe"
        , yourPasswordHasBeenSuccessfullyReset = "Votre mot de passe a été changé avec succès."
        , logIn = "Se connecter"
        }
    , titles =
        { notebook = "Notebook"
        , createAccount = "Création de compte"
        , login = "Se connecter"
        , redirect = "..."
        , home = "Notebook"
        , forgotPassword = "Mot de passe oublié"
        , emailVerification = "Vérification d'email"
        , resetPassword = "Réinitialisation"
        }
    }
