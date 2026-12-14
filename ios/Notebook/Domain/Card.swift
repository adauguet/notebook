//
//  Card.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 28/05/2021.
//

import Foundation

struct Card: Equatable {
    let id_ = UUID()
    
    let id: Int
    var prefix: String
    var givenName: String
    var middleName: String
    var familyName: String
    var previousFamilyName: String
    var suffix: String
    var nickname: String
    var phoneNumbers: [String]
    var emails: [String]
    var addresses: [Address]
    var note: String
    var imageURL: URL?
    
    var fullName: String {
        return [
            prefix,
            givenName.capitalized,
            middleName.uppercased(),
            familyName.uppercased(),
            suffix
        ]
        .filter { $0.isNotEmpty }
        .joined(separator: " ")
    }
}

extension Card: Codable {
    enum CodingKeys: String, CodingKey {
        case id
        case prefix
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case nickname
        case phoneNumbers = "phone_numbers"
        case emails
        case addresses
        case note
        case imageURL = "image_url"
    }
}

extension Card {
    static let antoine = Card(id: 0,
                              prefix: "",
                              givenName: "Antoine",
                              middleName: "",
                              familyName: "DAUGUET",
                              previousFamilyName: "",
                              suffix: "",
                              nickname: "",
                              phoneNumbers: ["06 00 00 00 03"],
                              emails: [],
                              addresses: [.rueDeLEglise, .impasseDuClosDuVieuxChene],
                              note: "",
                              imageURL: nil)
    static let victor = Card(id: 0,
                             prefix: "",
                             givenName: "Victor",
                             middleName: "",
                             familyName: "DAUGUET",
                             previousFamilyName: "",
                             suffix: "",
                             nickname: "",
                             phoneNumbers: [],
                             emails: [],
                             addresses: [],
                             note: "",
                             imageURL: nil)
}

extension Card {
    static let empty = Card(id: 0, prefix: "", givenName: "", middleName: "", familyName: "", previousFamilyName: "", suffix: "", nickname: "", phoneNumbers: [""], emails: [""], addresses: [.empty], note: "", imageURL: nil)
}
