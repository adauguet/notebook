//
//  Contact.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import Foundation

struct Contact: Identifiable {
    let id: Int
    let prefix: String?
    let givenName: String
    let familyName: String
    let previousFamilyName: String?
    let suffix: String?
    let avatarURL: URL?
    let emails: [String]
    let phoneNumbers: [String]
    let addresses: [Address]
    
    var fullName: String {
        return [
            prefix,
            givenName.capitalized,
            familyName.uppercased(),
            suffix
        ]
            .compactMap{ $0 }
            .joined(separator: " ")
    }
}

extension Contact: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case prefix
        case givenName = "first_name"
        case familyName = "last_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case avatarURL = "avatar_url"
        case emails
        case phoneNumbers = "phone_numbers"
        case addresses
    }
}

extension Contact {
    static let antoine = Contact(id: 1,
                prefix: nil,
                givenName: "Antoine",
                familyName: "DAUGUET",
                previousFamilyName: nil,
                suffix: nil,
                avatarURL: nil,
                emails: [
                    "person19@example.com",
                    "person8@example.com",
                ],
                phoneNumbers: ["06 00 00 00 03", "02 00 00 00 07"],
                addresses: [Address.rueDeLEglise, Address.impasseDuClosDuVieuxChene])
    static let alice = Contact(id: 2, prefix: nil, givenName: "alice", familyName: "DAUGUET", previousFamilyName: "BERNARD", suffix: nil, avatarURL: URL(string: "https://randomuser.me/api/portraits/women/51.jpg"), emails: [], phoneNumbers: [], addresses: [])
    static let donHenri = Contact(id: 3, prefix: "don", givenName: "Albert", familyName: "Martin", previousFamilyName: nil, suffix: "Jr", avatarURL: nil, emails: [], phoneNumbers: [], addresses: [])
}
