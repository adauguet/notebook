//
//  Contact.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation

struct Contact: Identifiable {
    let id: Int
    let firstName: String
    let lastName: String
    let emails: [String]
    let phoneNumbers: [String]
    let addresses: [Address]
    
    var fullName: String {
        return firstName.capitalized + " " + lastName.uppercased()
    }
}

extension Contact: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case emails
        case phoneNumbers = "phone_numbers"
        case addresses
    }
}
