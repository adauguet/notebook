//
//  Details.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import Foundation
import SwiftUI

struct Details {
    var firstName: String
    var lastName: String
    let avatarURL: URL?
    var emails: [String]
    var phoneNumbers: [String]
    var addresses: [Address]
    
    mutating func filterEmails() {
        emails = emails.filter { !$0.isEmpty }
    }
    
    mutating func filterPhoneNumbers() {
        phoneNumbers = phoneNumbers.filter { !$0.isEmpty }
    }
    
    mutating func filterAddresses() {
        addresses = addresses.filter { !$0.isEmpty }
    }
}

extension Details: Codable {
    enum CodingKeys: String, CodingKey {
        case firstName = "first_name"
        case lastName = "last_name"
        case avatarURL = "avatar_url"
        case emails
        case phoneNumbers = "phone_numbers"
        case addresses
    }
}
