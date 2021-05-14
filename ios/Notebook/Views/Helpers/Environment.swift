//
//  Environment.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 15/02/2021.
//

import Foundation
import Logging

public enum Environment {
    private static let infoDictionary: [String: Any] = {
        guard let dict = Bundle.main.infoDictionary else {
            fatalError("plist file not found")
        }
        return dict
    }()
    
    static let logger: Logger = {
        return Logger(label: "com.adauguet.notebook")
    }()

    static let rootURL: String = {
        guard let rootURLstring = Environment.infoDictionary["Root URL"] as? String else {
            fatalError("Root URL not set in plist for this environment")
        }
        return rootURLstring
    }()
    
    static let avatarURL: String = {
        guard let rootURLstring = Environment.infoDictionary["Avatars URL"] as? String else {
            fatalError("Avatars URL not set in plist for this environment")
        }
        return rootURLstring
    }()

    static let defaultUsername: String = {
        guard let defaultUsername = Environment.infoDictionary["Default username"] as? String else {
            fatalError("Default username not set in plist for this environment")
        }
        return defaultUsername
    }()
    
    static let defaultPassword: String = {
        guard let defaultPassword = Environment.infoDictionary["Default password"] as? String else {
            fatalError("Default password not set in plist for this environment")
        }
        return defaultPassword
    }()
}
