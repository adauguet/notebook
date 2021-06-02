//
//  Color+.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 03/03/2021.
//

import SwiftUI

// This can be deleted if iOS 13 support is dropped
extension Color {
    static var accent: Color {
        if #available(iOS 14.0, *) {
            return accentColor
        } else {
            return Color(red: 85/255, green: 191/255, blue: 209/255)
        }
    }
    
    struct Notebook {
        static var blue = Color("blue")
    }
}
