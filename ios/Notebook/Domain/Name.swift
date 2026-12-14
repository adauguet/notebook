//
//  Name.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 17/05/2021.
//

import Foundation

struct Name: Encodable {
    var prefix: String?
    var givenName: String
    var middleName: String?
    var familyName: String?
    var previousFamilyName: String?
    var suffix: String?
    
    enum Error: Swift.Error {
        case givenNameIsEmpty
        case familyNameIsEmpty
    }
    
    init(prefix: String, givenName: String, middleName: String, familyName: String, previousFamilyName: String, suffix: String) throws {
        
        if givenName.isEmpty { throw Error.givenNameIsEmpty }
        if familyName.isEmpty { throw Error.familyNameIsEmpty }
        
        self.prefix = prefix.isEmpty ? nil : prefix
        self.givenName = givenName
        self.middleName = middleName.isEmpty ? nil : middleName
        self.familyName = familyName
        self.previousFamilyName = previousFamilyName.isEmpty ? nil : previousFamilyName
        self.suffix = suffix.isEmpty ? nil : suffix
    }
                
    private enum CodingKeys: String, CodingKey {
        case prefix
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(prefix, forKey: .prefix)
        try container.encode(givenName, forKey: .givenName)
        try container.encode(middleName, forKey: .middleName)
        try container.encode(familyName, forKey: .familyName)
        try container.encode(previousFamilyName, forKey: .previousFamilyName)
        try container.encode(suffix, forKey: .suffix)
    }
}
