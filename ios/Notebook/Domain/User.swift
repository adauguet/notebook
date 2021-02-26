//
//  User.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import Foundation

struct User: Equatable, Identifiable {
    let id: Int
    let firstName: String
    let lastName: String
    let status: Status
}

extension User: Decodable {
    
    private enum Keys: CodingKey {
        case id, firstName, lastName, sentRequest, receivedRequest, since
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        
        self.id = try container.decode(Int.self, forKey: .id)
        self.firstName = try container.decode(String.self, forKey: .firstName)
        self.lastName = try container.decode(String.self, forKey: .lastName)
        if let since = try container.decodeIfPresent(Date.self, forKey: .since) {
            self.status = .contact(since: since)
        } else if let sentRequest = try container.decodeIfPresent(SentRequest.self, forKey: .sentRequest) {
            self.status = .requested(sentRequest: sentRequest)
        } else if let receivedRequest = try container.decodeIfPresent(ReceivedRequest.self, forKey: .receivedRequest) {
            self.status = .requesting(receivedRequest: receivedRequest)
        } else {
            self.status = .user
        }
    }
}

enum Status: Equatable {
    case user
    case requested(sentRequest: SentRequest)
    case requesting(receivedRequest: ReceivedRequest)
    case contact(since: Date)
}

struct SentRequest: Decodable, Equatable {
    let id: Int
    let sentAt: Date
}

struct ReceivedRequest: Decodable, Equatable {
    let id: Int
    let receivedAt: Date
    let ignoredAt: Date?
    
}
