//
//  JSONDecoder+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 09/03/2021.
//

import Foundation

extension JSONDecoder {
    
    convenience init(dateDecodingStrategy: DateDecodingStrategy) {
        self.init()
        self.dateDecodingStrategy = dateDecodingStrategy
    }
    
    static var `default`: JSONDecoder {
        return JSONDecoder(dateDecodingStrategy: .secondsSince1970)
    }
}
