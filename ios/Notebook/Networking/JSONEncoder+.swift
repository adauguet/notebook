//
//  JSONEncoder+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 09/03/2021.
//

import Foundation

extension JSONEncoder {
    
    convenience init(dateEncodingStrategy: DateEncodingStrategy) {
        self.init()
        self.dateEncodingStrategy = dateEncodingStrategy
    }
    
    static var `default`: JSONEncoder {
        return JSONEncoder(dateEncodingStrategy: .secondsSince1970)
    }
}
