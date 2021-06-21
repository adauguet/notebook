module Language.Fr exposing
    ( monthToString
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


landingTokens : LandingTokens
landingTokens =
    { logIn = "Se connecter"
    , createAnAccount = "Créer un compte"
    }


loginTokens : LoginTokens
loginTokens =
    { title = "CoRépertoire"
    , logIn = "Se connecter"
    , email = "Email"
    , password = "Mot de passe"
    , forgotPassword = "Mot de passe oublié ?"
    , errors = loginErrorTokens
    }


loginErrorTokens : LoginErrorTokens
loginErrorTokens =
    { errorInvalidEmailOrPassword = "Erreur : email ou mot de passe invalide."
    , errorEmailNotVerified = "Erreur : cet email n'est pas encore vérifié."
    , errorUnknown = "Erreur inconnue."
    , authErrorTokens = authErrorTokens
    }


contactsTokens : ContactsTokens
contactsTokens =
    { name = "Nom"
    , email = "Email"
    , phoneNumber = "Numéro de téléphone"
    , noContacts = "Aucun contact."
    , address = "Adresse"
    }


contactDetailsTokens : ContactDetailsTokens
contactDetailsTokens =
    { emails = "Emails"
    , phoneNumbers = "Numéros"
    , addresses = "Adresses"
    }


sentRequestsTokens : SentRequestsTokens
sentRequestsTokens =
    { name = "Nom"
    , requestDate = "Demande envoyée"
    , noSentRequests = "Aucune demande envoyée."
    , formatTimeInterval = formatTimeInterval
    }


receivedRequestsTokens : ReceivedRequestsTokens
receivedRequestsTokens =
    { name = "Nom"
    , receptionDate = "Demande reçue"
    , ignore = "Ignorer"
    , accept = "Accepter"
    , ignored = "Ignorée"
    , accepted = "Acceptée"
    , response = "Réponse"
    , noReceivedRequests = "Aucune demande reçue."
    , formatTimeInterval = formatTimeInterval
    }


profileTokens : ProfileTokens
profileTokens =
    { deleteMyAccount = "Supprimer mon compte"
    , editMyAccount = "Modifier mes coordonnées"
    , youDoNotHaveAnyInformation = "Vous n'avez pas renseigné de coordonnées."
    }


deleteAccountTokens : DeleteAccountTokens
deleteAccountTokens =
    { areYouAbsolutelySure = "Êtes vous absolument sûr ?"
    , pleaseEnterYourEmailAndPasswordToConfirm = "Merci d'entrer votre email et votre mot de passe pour confirmer."
    , email = "Email"
    , password = "Mot de passe"
    , deleteMyAccount = "Supprimer mon compte"
    , authErrorTokens = authErrorTokens
    }


homeTokens : HomeTokens
homeTokens =
    { profile = "Profil"
    , logOut = "Se déconnecter"
    , newContact = "Nouveau contact"
    , contacts = "Contacts"
    , sentRequest = "Demandes envoyées"
    , receivedRequest = "Demandes reçues"
    , contactsTokens = contactsTokens
    , contactDetailsTokens = contactDetailsTokens
    , sentRequestsTokens = sentRequestsTokens
    , receivedRequestsTokens = receivedRequestsTokens
    , profileTokens = profileTokens
    , deleteAccountTokens = deleteAccountTokens
    , search = "Rechercher"
    , personDetailsTokens = personDetailsTokens
    , editProfileTokens = editProfileTokens
    , myInfos = "Mes coordonnées"
    , formsTokens = formsTokens
    , formAnswerTokens = formAnswerTokens
    }


editProfileTokens : EditProfileTokens
editProfileTokens =
    { givenName = "Prénom"
    , familyName = "Nom"
    , email = "Email"
    , phoneNumber = "Numéro de téléphone"
    , addressStreet = "Adresse"
    , addressStreetLine2 = "Adresse ligne 2"
    , postalCode = "Code postal"
    , city = "Ville"
    , country = "Pays"
    , cancel = "Annuler"
    , save = "Enregistrer"
    }


createAccountTokens : CreateAccountTokens
createAccountTokens =
    { title = "CoRépertoire"
    , createYourAccount = "Créer votre compte CoRépertoire"
    , givenName = "Prénom"
    , familyName = "Nom"
    , email = "Email"
    , password = "Mot de passe"
    , confirmYourPassword = "Confirmer"
    , thisPasswordProtectsYourPersonnalData = "Ce mot de passe protège vos données personnelles. Utilisez au moins 8 caractères, 12 de préférence."
    , showPassword = "Afficher le mot de passe"
    , createAccount = "Créer mon compte"
    , creatingYourAccount = "Création de votre compte ..."
    , accountSuccessfullyCreated = "Votre compte a été créé avec succès !"
    , weSentYouAConfirmationEmail = "Nous avons envoyé un email de confirmation à l'adresse "
    , pleaseCheckYourInboxAndConfirmYourEmail = "Merci de cliquer sur le lien contenu dans le mail afin de confirmer votre adresse email."
    , seeYouSoon = "À tout de suite ! 😉"
    , errorDescription = createAccountErrorDescriptionTokens
    , logInInstead = "Se connecter"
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
    , emailSent =
        "Un email vous a été envoyé pour réinitialiser votre mot de passe. Merci de consulter votre boîte mail."
    , errors = forgotPasswordErrorTokens
    }


forgotPasswordErrorTokens : ForgotPasswordErrorTokens
forgotPasswordErrorTokens =
    { email = emailErrorTokens
    , network = "Erreur."
    }


resetPasswordTokens : ResetPasswordTokens
resetPasswordTokens =
    { resetYourPassword = "Réinitialisation du mot de passe"
    , password = "Nouveau mot de passe"
    , confirmYourPassword = "Confirmation"
    , resetPassword = "Réinitialiser"
    , yourPasswordHasBeenSuccessfullyReset = "Votre mot de passe a été changé avec succès !"
    , logIn = "Se connecter"
    , passwordErrorTokens = passwordErrorTokens
    }


titlesTokens : TitlesTokens
titlesTokens =
    { corepertoire = "CoRépertoire"
    , createAccount = "Création de compte"
    , login = "Se connecter"
    , redirect = "..."
    , home = "CoRépertoire"
    , forgotPassword = "Mot de passe oublié"
    , emailVerification = "Vérification d'email"
    , resetPassword = "Réinitialisation"
    , onboarding = "Accueil"
    , legal = "Mentions légales"
    , termsOfUse = "CGU"
    , form = "Formulaire"
    }


personDetailsTokens : PersonDetailsTokens
personDetailsTokens =
    { receivedRequestViewTokens = receivedRequestViewTokens
    , noContactInfo = "Aucune information"
    , requested = "Demande envoyée"
    , add = "Ajouter"
    }


receivedRequestViewTokens : ReceivedRequestViewTokens
receivedRequestViewTokens =
    { ignore = "Ignorer"
    , accept = "Accepter"
    , ignored = "Ignorée"
    }


createAccountErrorDescriptionTokens : CreateAccountErrorDescriptionTokens
createAccountErrorDescriptionTokens =
    { userAlreadyExists = "Cet email est déjà utilisé."
    , badRequest = "Erreur dans la demande."
    , other = \_ -> "Erreur inconnue."
    , authErrorTokens = authErrorTokens
    , accountDataErrorTokens = accountDataErrorTokens
    }


passwordErrorTokens : PasswordErrorTokens
passwordErrorTokens =
    { passwordMustBeAtLeast = \length -> "Le mot de passe doit faire au moins " ++ String.fromInt length ++ " caractères."
    , hashingError = "Une erreur est survenue."
    }


authErrorTokens : AuthErrorTokens
authErrorTokens =
    { emailErrorTokens = emailErrorTokens
    , passwordErrorTokens = passwordErrorTokens
    }


accountDataErrorTokens : AccountDataErrorTokens
accountDataErrorTokens =
    { givenNameIsEmpty = "Le prénom ne doit pas être vide."
    , familyNameIsEmpty = "Le nom ne doit pas être vide."
    , emailErrorTokens = emailErrorTokens
    , passwordErrorTokens = passwordErrorTokens
    , passwordsDoNotMatch = "Les mots de passe ne correspondent pas."
    }


emailErrorTokens : EmailErrorTokens
emailErrorTokens =
    "Email invalide."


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


formsTokens : FormsTokens
formsTokens =
    {}


formAnswerTokens : FormAnswerTokens
formAnswerTokens =
    { givenName = "Prénom"
    , lastName = "Nom"
    , street = "Adresse"
    , streetLine2 = "Adresse ligne 2"
    , postalCode = "Code postal"
    , city = "Ville"
    , country = "Pays"
    , formatFirstNames = \a b -> a ++ " et " ++ b
    , formatTimeInterval = formatTimeInterval
    }
