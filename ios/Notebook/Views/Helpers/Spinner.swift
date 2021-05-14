//
//  Spinner.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 02/03/2021.
//

import SwiftUI

struct Spinner: View {
    var body: some View {
        if #available(iOS 14, *) {
            return AnyView(ProgressView()
                .frame(maxHeight: .infinity))
        } else {
            return AnyView(ActivityIndicator(isAnimating: .constant(true), style: .medium)
                .frame(maxHeight: .infinity))
        }
    }
}
