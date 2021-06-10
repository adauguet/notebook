//
//  User.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import Foundation

struct User: Equatable, Identifiable {
    let id: Int
    let prefix: String?
    let givenName: String
    let middleName: String?
    let familyName: String
    let previousFamilyName: String?
    let suffix: String?
    let avatarURL: URL?
    let status: Status
    
    var fullName: String {
        fullNameFormatter(givenName: givenName, familyName: familyName)
    }
}

extension User {
    init(givenName: String, familyName: String, status: Status) {
        self.id = 0
        self.prefix = ""
        self.givenName = givenName
        self.middleName = ""
        self.familyName = familyName
        self.previousFamilyName = ""
        self.suffix = ""
        self.avatarURL = nil
        self.status = status
    }
}

func fullNameFormatter(givenName: String, familyName: String) -> String {
    return familyName.uppercased() + " " + givenName.capitalized
}

extension User: Decodable {
    
    private enum Keys: String, CodingKey {
        case id
        case prefix = "prefix"
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix = "suffix"
        case avatarURL = "avatar_url"
        case sentRequest = "sent_request"
        case receivedRequest = "received_request"
        case since
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Keys.self)
        
        self.id = try container.decode(Int.self, forKey: .id)
        
        self.prefix = try container.decode(String?.self, forKey: .prefix)
        self.givenName = try container.decode(String.self, forKey: .givenName)
        self.middleName = try container.decode(String?.self, forKey: .middleName)
        self.familyName = try container.decode(String.self, forKey: .familyName)
        self.previousFamilyName = try container.decode(String?.self, forKey: .previousFamilyName)
        self.suffix = try container.decode(String?.self, forKey: .suffix)
        
        self.avatarURL = try container.decode(URL?.self, forKey: .avatarURL)
        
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

extension User {
    enum Status: Equatable {
        case user
        case requested(sentRequest: SentRequest)
        case requesting(receivedRequest: ReceivedRequest)
        case contact(since: Date)
    }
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
