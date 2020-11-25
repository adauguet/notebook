module Language.Fr exposing
    ( formatTimeInterval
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
            "Les mots de passe doivent être identique."

        Password.PasswordIsLessThan length ->
            "Le mot de passe doit faire au moins " ++ String.fromInt length ++ " caractères."


landingTokens : LandingTokens
landingTokens =
    { logIn = "Se connecter"
    , createAnAccount = "Créer un compte"
    }


loginTokens : LoginTokens
loginTokens =
    { title = "Notebook"
    , logIn = "Se connecter"
    , email = "Email"
    , password = "Mot de passe"
    , forgotPassword = "Mot de passe oublié ?"
    , errorInvalidEmailOrPassword = "Erreur: email ou mot de passe invalide."
    , errorEmailNotVerified = "Erreur : cet email n'est pas encore vérifié."
    , errorUnknown = "Erreur inconnue."
    , passwordErrorDescription = passwordErrorDescription
    }


contactsTokens : ContactsTokens
contactsTokens =
    { name = "Nom"
    , email = "Email"
    , phoneNumber = "Numéro de téléphone"
    , noContacts = "Aucun contact."
    }


contactDetailsTokens : ContactDetailsTokens
contactDetailsTokens =
    { emails = "Emails"
    , phoneNumbers = "Numéros"
    , addresses = "Addresses"
    }


sentRequestsTokens : SentRequestsTokens
sentRequestsTokens =
    { name = "Nom"
    , requestDate = "Requête envoyée"
    , noSentRequests = "Aucune invitation envoyée."
    }


receivedRequestsTokens : ReceivedRequestsTokens
receivedRequestsTokens =
    { name = "Nom"
    , receptionDate = "Requête reçue"
    , ignore = "Ignorer"
    , accept = "Accepter"
    , ignored = "Ignorée"
    , accepted = "Acceptée"
    , response = "Réponse"
    , noReceivedRequests = "Aucune invitation reçue."
    }


profileTokens : ProfileTokens
profileTokens =
    { deleteMyAccount = "Supprimer mon compte"
    , editMyAccount = "Editer mon profil"
    , youDoNotHaveAnyInformation = "Votre profil est vide."
    }


deleteAccountTokens : DeleteAccountTokens
deleteAccountTokens =
    { areYouAbsolutelySure = "Êtes vous absolument sûr?"
    , pleaseEnterYourEmailAndPasswordToConfirm = "Merci d'entrer votre email et votre mot de passe pour confirmer."
    , email = "Email"
    , password = "Mot de passe"
    , deleteMyAccount = "Supprimer mon compte"
    , passwordErrorDescription = passwordErrorDescription
    }


homeTokens : HomeTokens
homeTokens =
    { profile = "Profil"
    , logOut = "Se déconnecter"
    , newContact = "Nouveau contact"
    , contacts = "Contacts"
    , sentRequest = "Requêtes envoyées"
    , receivedRequest = "Requêtes reçues"
    , contactsTokens = contactsTokens
    , contactDetailsTokens = contactDetailsTokens
    , sentRequestsTokens = sentRequestsTokens
    , receivedRequestsTokens = receivedRequestsTokens
    , profileTokens = profileTokens
    , deleteAccountTokens = deleteAccountTokens
    , search = "Rechercher"
    , personDetailsTokens = personDetailsTokens
    , editProfileTokens = editProfileTokens
    }


editProfileTokens : EditProfileTokens
editProfileTokens =
    { firstName = "Prénom"
    , lastName = "Nom"
    , email = "Email"
    , phoneNumber = "Numéro de téléphone"
    , addressStreet = "Addresse"
    , addressStreetLine2 = "Addresse ligne 2"
    , postalCode = "Code postal"
    , city = "Ville"
    , country = "Pays"
    , cancel = "Annuler"
    , save = "Enregistrer"
    }


createAccountTokens : CreateAccountTokens
createAccountTokens =
    { title = "Notebook"
    , createYourAccount = "Créer un compte Notebook"
    , firstName = "Prénom"
    , lastName = "Nom"
    , email = "Email"
    , password = "Mot de passe"
    , confirmYourPassword = "Confirmer le mot de passe"
    , createAccount = "Créer un compte"
    , creatingYourAccount = "Création de votre compte..."
    , weSentYouAConfirmationEmail = "Nous vous avons envoyé un email de confirmation."
    , pleaseCheckYourInboxAndConfirmYourEmail = "Merci de vérifier votre boîte mail et de confirmer votre email."
    , passwordErrorDescription = passwordErrorDescription
    , createAccountErrorDescription = createAccountErrorDescription
    }


emailVerificationTokens : EmailVerificationTokens
emailVerificationTokens =
    { yourEmailHasBeenSuccessfullyVerified = "Votre email a été vérifié."
    , logIn = "Se connecter"
    }


forgotPasswordTokens : ForgotPasswordTokens
forgotPasswordTokens =
    { resetYourPassword = "Réinitialiser mon mot de passe"
    , email = "Email"
    , resetPassword = "Réinitialiser"
    , resettingYourPassword = "Réinitialisation de votre mot de passe ..."
    , anEmailHasBeenSentToResetYourPasswordPleaseCheckYourInbox =
        "Un email vous a été envoyé pour réinitialiser votre mot de passe. Merci de vérifier votre boîte mail."
    }


resetPasswordTokens : ResetPasswordTokens
resetPasswordTokens =
    { resetYourPassword = "Réinitialisation du mot de passe"
    , password = "Nouveau mot de passe"
    , confirmYourPassword = "Confirmation du nouveau mot de passe"
    , resetPassword = "Réinitialiser mon mot de passe"
    , yourPasswordHasBeenSuccessfullyReset = "Votre mot de passe a été changé avec succès."
    , logIn = "Se connecter"
    , passwordErrorDescription = passwordErrorDescription
    }


titlesTokens : TitlesTokens
titlesTokens =
    { notebook = "Notebook"
    , createAccount = "Création de compte"
    , login = "Se connecter"
    , redirect = "..."
    , home = "Notebook"
    , forgotPassword = "Mot de passe oublié"
    , emailVerification = "Vérification d'email"
    , resetPassword = "Réinitialisation"
    }


personDetailsTokens : PersonDetailsTokens
personDetailsTokens =
    { receivedRequestViewTokens = receivedRequestViewTokens
    , noContactInfo = "Aucune information"
    , invited = "Invité"
    , connect = "Connecter"
    }


receivedRequestViewTokens : ReceivedRequestViewTokens
receivedRequestViewTokens =
    { ignore = "Ignorer"
    , accept = "Accepter"
    , ignored = "Ignorée"
    }


createAccountErrorDescription : CreateAccount.Error -> String
createAccountErrorDescription error =
    case error of
        CreateAccount.UserAlreadyExists ->
            "Cet email est déjà utilisé."

        CreateAccount.BadRequest ->
            "Erreur dans la requête."

        CreateAccount.Other _ ->
            "Erreur inconnue."

        CreateAccount.PasswordsDoNotMatch ->
            "Les mots de passe ne sont pas identiques."

        CreateAccount.AuthIsInvalid e ->
            passwordErrorDescription e

        CreateAccount.AccountDataIdInvalid errors ->
            String.join "\n" errors
