//
//  Account.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import Foundation

struct Account: Encodable {
    let firstName: String
    let lastName: String
    let email: Email
    let password: Password
    
    init(firstName: String, lastName: String, email: String, password: String, confirmPassword: String) throws {
        guard !firstName.isEmpty else { throw AccountError.FirstNameIsEmpty }
        guard !lastName.isEmpty else { throw AccountError.LastNameIsEmpty }
        guard let emailAddress = Email(rawValue: email) else { throw AccountError.EmailIsInvalid }
        guard password.count >= 8 else { throw AccountError.PasswordIsLessThan(length: 8)}
        guard password == confirmPassword else { throw AccountError.PasswordsDoNotMatch }
        guard let password = try? Password(email: email, password: password) else { throw AccountError.PasswordHashingFailed }
        self.firstName = firstName
        self.lastName = lastName
        self.email = emailAddress
        self.password = password
    }
}

enum AccountError: Error {
    case FirstNameIsEmpty
    case LastNameIsEmpty
    case EmailIsInvalid
    case PasswordIsLessThan(length: Int)
    case PasswordHashingFailed
    case PasswordsDoNotMatch
}

extension AccountError {
    var description: String {
        switch self {
        case .FirstNameIsEmpty:
            return "Le prénom ne doit pas être vide."
        case .LastNameIsEmpty:
            return "Le nom ne doit pas être vide."
        case .EmailIsInvalid:
            return "L'adresse email doit être valide."
        case .PasswordHashingFailed:
            return "Une erreur est survenue dans le cryptage du mot de passe."
        case .PasswordIsLessThan(let length):
            return "Le mot de passe doit contenir au moins \(length) caractères."
        case .PasswordsDoNotMatch:
            return "Les mots de passe doivent être identiques."
        }
    }
}
