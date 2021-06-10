//
//  FilledButton.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import SwiftUI

struct FilledButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration
            .label
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.5 : 1))
            .foregroundColor(.white)
            .cornerRadius(5)
    }
}

struct FilledButtonStyle2: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration
            .label
            .padding(horizontal: 16, vertical: 8)
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.5 : 1))
            .foregroundColor(.white)
            .cornerRadius(5)
    }
}
