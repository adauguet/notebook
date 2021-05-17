//
//  Address.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import Foundation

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
