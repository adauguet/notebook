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
    
    var fullName: String {
        fullNameFormatter(firstName: firstName, lastName: lastName)
    }
}

func fullNameFormatter(firstName: String, lastName: String) -> String {
    return lastName.uppercased() + " " + firstName.capitalized
}

extension User: Decodable {
    
    private enum Keys: String, CodingKey {
        case id
        case firstName = "first_name"
        case lastName = "last_name"
        case sentRequest = "sent_request"
        case receivedRequest = "received_request"
        case since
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

struct SentRequest: Equatable {
    let id: Int
    let sentAt: Date
}

extension SentRequest: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case sentAt = "sent_at"
    }
}

struct ReceivedRequest: Equatable {
    let id: Int
    let receivedAt: Date
    let ignoredAt: Date?
}

extension ReceivedRequest: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case receivedAt = "received_at"
        case ignoredAt = "ignored_at"
    }
}
