//
//  Bundle+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 02/06/2021.
//

import Foundation

extension Bundle {
    var shortVersionString: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }

    var buildVersion: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
}
