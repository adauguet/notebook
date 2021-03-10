//
//  TextButtonStyle.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import SwiftUI

struct TextButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration
            .label
            .foregroundColor(Color.accent.opacity(configuration.isPressed ? 0.5 : 1))
    }
}
