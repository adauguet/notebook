//
//  Address.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import Foundation
import Contacts

struct Address: Hashable {
    var street: String
    var streetLine2: String
    var postalCode: String
    var city: String
    var country: String
        
    static var empty: Address {
        return Address(street: "", streetLine2: "", postalCode: "", city: "", country: "")
    }
    
    var isEmpty: Bool {
        self == .empty
    }
    
    var isNotEmpty: Bool {
        !isEmpty
    }
    
    var string: String {
        [street, streetLine2, postalCode, city, country].filter({ !$0.isEmpty }).joined(separator: " ")
    }
}

extension Address: Codable {
    enum CodingKeys: String, CodingKey {
        case street
        case streetLine2 = "street_line_2"
        case postalCode = "postal_code"
        case city
        case country
    }
}

extension Address {
    static let rueDeLEglise = Address(street: "1 rue de la Paix", streetLine2: "", postalCode: "75002", city: "PARIS", country: "")
    static let impasseDuClosDuVieuxChene = Address(street: "10 rue des Lilas", streetLine2: "", postalCode: "69001", city: "LYON", country: "FRANCE")
}

extension Address {
    init(address: CNPostalAddress) {
        let lines = address.street.split(separator: "\n")
        self.street = lines.first.map(String.init) ?? ""
        self.streetLine2 = lines.dropFirst().joined(separator: "\n")
        self.postalCode = address.postalCode
        self.city = address.city
        self.country = address.country
    }
}
