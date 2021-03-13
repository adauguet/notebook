//
//  Padding.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 09/03/2021.
//

import SwiftUI

struct Padding: ViewModifier {
    let horizontal: CGFloat
    let vertical: CGFloat
    
    func body(content: Content) -> some View {
        content.padding(EdgeInsets(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal))
    }
}

extension View {
    func padding(horizontal: CGFloat, vertical: CGFloat) -> some View {
        self.modifier(Padding(horizontal: horizontal, vertical: vertical))
    }
}
