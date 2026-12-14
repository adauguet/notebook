//
//  Contact.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/05/2021.
//

import Foundation

enum Contact: Identifiable {
    var id: UUID {
        switch self {
        case .card(let card):
            return card.id_
        case .user(let user):
            return user.id_
        }
    }
    
    var fullName: String {
        switch self {
        case .card(let card):
            return card.fullName
        case .user(let user):
            return user.fullName
        }
    }
    
    case user(User)
    case card(Card)
    
    struct User: Equatable, Decodable {
        let id_ = UUID()
        
        let id: Int
        let prefix: String?
        let givenName: String
        let middleName: String?
        let familyName: String
        let previousFamilyName: String?
        let suffix: String?
        let avatarURL: URL?
        let phoneNumbers: [String]
        let emails: [String]
        let addresses: [Address]
                
        enum CodingKeys: String, CodingKey {
            case id
            case prefix
            case givenName = "given_name"
            case middleName = "middle_name"
            case familyName = "family_name"
            case previousFamilyName = "previous_family_name"
            case suffix
            case avatarURL = "avatar_url"
            case phoneNumbers = "phone_numbers"
            case emails = "emails"
            case addresses = "addresses"
        }
        
        var fullName: String {
            return [
                prefix,
                givenName.capitalized,
                middleName?.uppercased(),
                familyName.uppercased(),
                suffix
            ]
            .compactMap{ $0 }
            .joined(separator: " ")
        }
                
        static let alice = User(id: 0,
                                 prefix: "Mme",
                                 givenName: "Alice",
                                 middleName: "BERNARD",
                                 familyName: "DAUGUET",
                                 previousFamilyName: nil,
                                 suffix: "Junior",
                                 avatarURL: URL(string: "https://randomuser.me/api/portraits/women/51.jpg"),
                                 phoneNumbers: ["06 00 00 00 06"],
                                 emails: [],
                                 addresses: [])
        static let donHenri = User(id: 0,
                                   prefix: "don",
                                   givenName: "Albert",
                                   middleName: nil,
                                   familyName: "MARTIN",
                                   previousFamilyName: nil,
                                   suffix: nil,
                                   avatarURL: nil,
                                   phoneNumbers: [],
                                   emails: ["person23@example.com"],
                                   addresses: [])
    }    
}

extension Contact: Decodable {
    
    enum CodingKeys: CodingKey {
        case user, card
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let key = container.allKeys.first
        switch key {
        case .card:
            let card = try container.decode(Card.self, forKey: .card)
            self = .card(card)
        case .user:
            let user = try container.decode(User.self, forKey: .user)
            self = .user(user)
        default:
            throw DecodingError.dataCorrupted(DecodingError.Context(codingPath: container.codingPath, debugDescription: "Unable to decode Contact enum."))
        }
    }
}

extension Contact: Equatable {}
