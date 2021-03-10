//
//  Account.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import Foundation

struct Account {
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

extension Account: Encodable {
    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case email
        case password
    }
}
