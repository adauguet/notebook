//
//  Contact.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation

struct Contact: Decodable, Identifiable {
    let id: Int
    let firstName: String
    let lastName: String
    let emails: [String]
    let phoneNumbers: [String]
    let addresses: [Address]
}

struct Address: Decodable, Hashable
{
    let street: String
    let streetLine2: String
    let postalCode: String
    let city: String
    let country: String
}
