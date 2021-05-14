//
//  LoadingOverlay.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 14/05/2021.
//

import SwiftUI

struct LoadingOverlay<Content>: View where Content: View {
    @ViewBuilder let content: () -> Content
    
    var body: some View {
        ZStack {
            content()
            if #available(iOS 14.0, *) {
                Color(.sRGB, white: 1, opacity: 0.5)
                    .ignoresSafeArea()
            } else {
                Color(.sRGB, white: 1, opacity: 0.5)
                    .edgesIgnoringSafeArea(.all)
            }
            Spinner()
        }
    }
}
