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
}

extension CurrentUser: Decodable {
    private enum CodingKeys: String, CodingKey {
        case id
        case hasCompletedOnboarding = "has_completed_onboarding"
        case prefix
        case givenName = "first_name"
        case middleName = "middle_name"
        case familyName = "last_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case avatarURL = "avatar_url"
    }
}
