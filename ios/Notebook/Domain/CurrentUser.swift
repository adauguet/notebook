//
//  CurrentUser.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import Foundation

struct CurrentUser {
    let id: Int
    let hasCompletedOnboarding: Bool
    
    let prefix: String?
    let givenName: String
    let middleName: String?
    let familyName: String
    let previousFamilyName: String?
    let suffix: String?
    let avatarURL: URL?
    
    let emails: [Email]
    let phoneNumbers: [String]
    let addresses: [Address]
}

extension CurrentUser: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id
        case hasCompletedOnboarding = "has_completed_onboarding"
        case prefix
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case avatarURL = "avatar_url"
        case emails = "emails"
        case phoneNumbers = "phone_numbers"
        case addresses = "addresses"
    }
}

extension CurrentUser {
    static var antoine: CurrentUser {
        CurrentUser(
            id: 0,
            hasCompletedOnboarding: false,
            prefix: nil,
            givenName: "Antoine",
            middleName: nil,
            familyName: "DAUGUET",
            previousFamilyName: nil,
            suffix: nil,
            avatarURL: nil,
            emails: [Email(rawValue: "person19@example.com")!],
            phoneNumbers: ["06 00 00 00 03"],
            addresses: [Address.rueDeLEglise]
        )
    }
    static var antoine2addresses = CurrentUser(
        id: 0,
        hasCompletedOnboarding: false,
        prefix: nil,
        givenName: "Antoine",
        middleName: nil,
        familyName: "DAUGUET",
        previousFamilyName: nil,
        suffix: nil,
        avatarURL: nil,
        emails: [Email(rawValue: "person19@example.com")!],
        phoneNumbers: ["06 00 00 00 03"],
        addresses: [Address.rueDeLEglise, Address.impasseDuClosDuVieuxChene]
    )
    static var withoutPhones: CurrentUser {
        CurrentUser(
            id: 0,
            hasCompletedOnboarding: false,
            prefix: nil,
            givenName: "Antoine",
            middleName: nil,
            familyName: "DAUGUET",
            previousFamilyName: nil,
            suffix: nil,
            avatarURL: nil,
            emails: [Email(rawValue: "person19@example.com")!],
            phoneNumbers: [],
            addresses: [Address.rueDeLEglise]
        )
    }
}
