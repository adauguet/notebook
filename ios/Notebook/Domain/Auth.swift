//
//  Auth.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation
import CryptoSwift

struct Auth: Encodable {
    let email: String
    let password: String
    
    init(email: String, password: String) throws {
        let salt = Array((email + "UQZbWhg2FFJ7da9e").utf8)
        self.email = email
        self.password = try PKCS5.PBKDF2(password: Array(password.utf8), salt: salt, iterations: 4096, keyLength: 32, variant: .sha1)
            .calculate()
            .toHexString()
    }
}
