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
}
