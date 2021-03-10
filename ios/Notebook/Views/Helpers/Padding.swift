//
//  Padding.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 09/03/2021.
//

import SwiftUI

struct Padding: ViewModifier {
    let x: CGFloat
    let y: CGFloat
    
    func body(content: Content) -> some View {
        content.padding(EdgeInsets(top: y, leading: x, bottom: y, trailing: x))
    }
}

extension View {
    func padding(x: CGFloat, y: CGFloat) -> some View {
        self.modifier(Padding(x: x, y: y))
    }
}
