//
//  Password.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import Foundation
import CryptoSwift

struct Password {
    private let data: Array<UInt8>
    init(email: Email, password: String) throws {
        let salt = Array((email.rawValue + "UQZbWhg2FFJ7da9e").utf8)
        self.data = try PKCS5.PBKDF2(password: Array(password.utf8), salt: salt, iterations: 4096, keyLength: 32, variant: .sha1)
            .calculate()
    }
}

extension Password: Encodable {
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        print(self.data.toHexString())
        try container.encode(self.data.toHexString())
    }
}
