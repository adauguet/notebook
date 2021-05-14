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
