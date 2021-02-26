//
//  Password.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import Foundation
import CryptoSwift

struct Password {
    let data: String
    init(email: String, password: String) throws {
        let salt = Array((email + "UQZbWhg2FFJ7da9e").utf8)
        self.data = try PKCS5.PBKDF2(password: Array(password.utf8), salt: salt, iterations: 4096, keyLength: 32, variant: .sha1)
            .calculate()
            .toHexString()
    }
}

extension Password: Encodable {
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(self.data)
    }
}
