//
//  Details.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import Foundation
import SwiftUI

struct CurrentUserData {
    var prefix: String?
    var givenName: String
    var middleName: String?
    var familyName: String
    var previousFamilyName: String?
    var suffix: String?
    let avatarURL: URL?
    var phoneNumbers: [String]
    var emails: [String]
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

extension CurrentUserData: Codable {
    enum CodingKeys: String, CodingKey {
        case prefix
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case avatarURL = "avatar_url"
        case phoneNumbers = "phone_numbers"
        case emails
        case addresses
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(prefix, forKey: .prefix)
        try container.encode(givenName, forKey: .givenName)
        try container.encode(middleName, forKey: .middleName)
        try container.encode(familyName, forKey: .familyName)
        try container.encode(previousFamilyName, forKey: .previousFamilyName)
        try container.encode(suffix, forKey: .suffix)
        try container.encode(avatarURL, forKey: .avatarURL)
        try container.encode(phoneNumbers, forKey: .phoneNumbers)
        try container.encode(emails, forKey: .emails)
        try container.encode(addresses, forKey: .addresses)
    }
}
