//
//  Auth.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation

struct Auth: Encodable {
    let email: Email
    let password: Password
    
    init?(email: Email, password: String) throws {
        self.email = email
        self.password = try Password(email: email, password: password)
    }
}
