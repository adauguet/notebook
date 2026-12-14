//
//  Spinner.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 02/03/2021.
//

import SwiftUI

struct Spinner: View {
    var body: some View {
        return AnyView(ProgressView()
            .frame(maxHeight: .infinity))
    }
}
