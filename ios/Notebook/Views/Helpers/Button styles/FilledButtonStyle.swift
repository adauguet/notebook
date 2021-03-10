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
            .background(Color.accent.opacity(configuration.isPressed ? 0.5 : 1))
            .foregroundColor(.white)
            .cornerRadius(5)
    }
}
