//
//  Auth.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation

struct Auth {
    let email: String
    let password: Password
    
    init(email: String, password: String) throws {
        self.email = email
        self.password = try Password(email: email, password: password)
    }
}

extension Auth: Encodable {}
