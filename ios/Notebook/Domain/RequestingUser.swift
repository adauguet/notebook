//
//  ReceivedRequest.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 20/01/2021.
//

import Foundation

struct RequestingUser: Identifiable, Equatable {
    let id: Int
    let firstName: String
    let lastName: String
    let avatarURL: URL?
    let receivedAt: Date
    let deniedAt: Date?
    
    var fullName: String {
        fullNameFormatter(firstName: firstName, lastName: lastName)
    }
}

extension RequestingUser: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case avatarURL = "avatar_url"
        case receivedAt = "received_at"
        case deniedAt = "denied_at"
    }
}
