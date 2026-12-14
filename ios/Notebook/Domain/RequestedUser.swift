//
//  RequestedUser.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation

struct RequestedUser: Identifiable, Equatable {
    let id: Int
    let givenName: String
    let familyName: String
    let avatarURL: URL?
    let sentAt: Date
    
    var fullName: String {
        fullNameFormatter(givenName: givenName, familyName: familyName)
    }
}

extension RequestedUser: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case givenName = "given_name"
        case familyName = "family_name"
        case avatarURL = "avatar_url"
        case sentAt = "sent_at"
    }
}
