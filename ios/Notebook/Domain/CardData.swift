//
//  ContactData.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/05/2021.
//

import Foundation
import Contacts

struct CardData {
    var prefix: String
    var givenName: String
    var middleName: String
    var familyName: String
    var previousFamilyName: String
    var suffix: String
    var nickname: String
    var phoneNumbers: [String]
    var emails: [String]
    var addresses: [Address]
    var note: String
}

extension CardData {
    init(contact: CNContact) {
        self.prefix = contact.namePrefix
        self.givenName = contact.givenName
        self.middleName = contact.middleName
        self.familyName = contact.familyName
        self.previousFamilyName = contact.previousFamilyName
        self.suffix = contact.nameSuffix
        self.nickname = contact.nickname
        
        self.phoneNumbers = contact.phoneNumbers.map { $0.value.stringValue }
        self.emails = contact.emailAddresses.map { String($0.value) }
        self.addresses = contact.postalAddresses.map { Address.init(address: $0.value) }
        
        self.note = contact.note
    }
}

extension CardData: Encodable {
    enum CodingKeys: String, CodingKey {
        case prefix
        case givenName = "given_name"
        case middleName = "middle_name"
        case familyName = "family_name"
        case previousFamilyName = "previous_family_name"
        case suffix
        case nickname
        case phoneNumbers = "phone_numbers"
        case emails
        case addresses
        case note
    }
}

extension CardData: Equatable {}

extension CardData: Hashable {}

extension CardData {
    static let antoine =
        CardData(prefix: "", givenName: "Antoine", middleName: "", familyName: "DAUGUET", previousFamilyName: "", suffix: "", nickname: "", phoneNumbers: [], emails: [], addresses: [], note: "")
    static let alice =
        CardData(prefix: "", givenName: "Alice", middleName: "", familyName: "DAUGUET", previousFamilyName: "BERNARD", suffix: "", nickname: "Lucette", phoneNumbers: [], emails: [], addresses: [], note: "")
    static let many: [CardData] = Array(repeating: antoine, count: 20)
    static let antoine2 = CardData(prefix: "", givenName: "Antoine", middleName: "", familyName: "DAUGUET", previousFamilyName: "", suffix: "", nickname: "", phoneNumbers: ["06 00 00 00 03"], emails: ["person19@example.com", "person8@example.com"], addresses: [], note: "")

}

extension CardData {
    init(card: Card) {
        self.prefix = card.prefix
        self.givenName = card.givenName
        self.middleName = card.middleName
        self.familyName = card.familyName
        self.previousFamilyName = card.previousFamilyName
        self.suffix = card.suffix
        self.nickname = card.nickname
        self.phoneNumbers = card.phoneNumbers
        self.emails = card.emails
        self.addresses = card.addresses
        self.note = card.note
    }
}
