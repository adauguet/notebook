//
//  FilledButton.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 24/02/2021.
//

import SwiftUI

struct FilledButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration
            .label
            .background(Color.accentColor.opacity(configuration.isPressed ? 0.5 : 1))
            .foregroundColor(.white)
            .cornerRadius(5)
    }
}

//struct OutlineButton: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration
//            .label
//            .padding(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
//            .foregroundColor(.accentColor)
//            .background(
//                RoundedRectangle(cornerRadius: 5, style: .continuous)
//                    .stroke(Color.accentColor, lineWidth: 2)
//            )
//    }
//}

//struct TextButton: ButtonStyle {
//    func makeBody(configuration: Configuration) -> some View {
//        configuration
//            .label
//            .padding(EdgeInsets(top: 10, leading: 20, bottom: 10, trailing: 20))
//            .foregroundColor(.accentColor)
//    }
//}
