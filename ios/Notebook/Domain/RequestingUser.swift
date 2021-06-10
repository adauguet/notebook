//
//  ReceivedRequest.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation

struct RequestingUser: Identifiable, Equatable {
    let id: Int
    let givenName: String
    let familyName: String
    let avatarURL: URL?
    let receivedAt: Date
    let deniedAt: Date?
    
    var fullName: String {
        fullNameFormatter(givenName: givenName, familyName: familyName)
    }
}

extension RequestingUser: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case givenName = "given_name"
        case familyName = "family_name"
        case avatarURL = "avatar_url"
        case receivedAt = "received_at"
        case deniedAt = "denied_at"
    }
}
