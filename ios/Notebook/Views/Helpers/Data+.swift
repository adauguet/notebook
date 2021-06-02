//
//  Data+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 01/06/2021.
//

import Foundation

extension Data {
    var sizeDescription: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useMB, .useKB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(self.count))
    }
}
