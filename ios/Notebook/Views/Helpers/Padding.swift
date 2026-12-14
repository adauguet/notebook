//
//  Padding.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 09/03/2021.
//

import SwiftUI

struct PaddingHF: ViewModifier {
    let horizontal: CGFloat
    let vertical: CGFloat
    
    func body(content: Content) -> some View {
        content.padding(EdgeInsets(top: vertical, leading: horizontal, bottom: vertical, trailing: horizontal))
    }
}

struct Padding: ViewModifier {
    let top: CGFloat
    let leading: CGFloat
    let bottom: CGFloat
    let trailing: CGFloat

    func body(content: Content) -> some View {
        content.padding(EdgeInsets(top: top, leading: leading, bottom: bottom, trailing: trailing))
    }
}

extension View {
    func padding(horizontal: CGFloat, vertical: CGFloat) -> some View {
        self.modifier(PaddingHF(horizontal: horizontal, vertical: vertical))
    }
    
    func padding(top: CGFloat = 0, leading: CGFloat = 0, bottom: CGFloat = 0, trailing: CGFloat = 0) -> some View {
        self.modifier(Padding(top: top, leading: leading, bottom: bottom, trailing: trailing))
    }
}
