//
//  Account.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import Foundation

struct Account {
    let givenName: String
    let familyName: String
    let email: Email
    let password: Password
    
    init(givenName: String, familyName: String, emailStr: String, password: String, confirmPassword: String) throws {
        guard !givenName.isEmpty else { throw AccountError.GivenNameIsEmpty }
        guard !familyName.isEmpty else { throw AccountError.FamilyNameIsEmpty }
        guard let email = Email(rawValue: emailStr) else { throw AccountError.EmailIsInvalid }
        guard password.count >= 8 else { throw AccountError.PasswordIsLessThan(length: 8)}
        guard password == confirmPassword else { throw AccountError.PasswordsDoNotMatch }
        guard let password = try? Password(email: email, password: password) else { throw AccountError.PasswordHashingFailed }
        self.givenName = givenName
        self.familyName = familyName
        self.email = email
        self.password = password
    }
}

enum AccountError: Error {
    case GivenNameIsEmpty
    case FamilyNameIsEmpty
    case EmailIsInvalid
    case PasswordIsLessThan(length: Int)
    case PasswordHashingFailed
    case PasswordsDoNotMatch
}

extension Account: Encodable {
    enum CodingKeys: String, CodingKey {
        case givenName = "given_name"
        case familyName = "family_name"
        case email
        case password
    }
}
