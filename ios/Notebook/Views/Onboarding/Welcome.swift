//
//  Welcome.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

struct Welcome: View {
    let onClickStart: () -> Void
    
    var body: some View {
        VStack(spacing: 32) {
            Logo()
            Text("Welcome!").font(.largeTitle)
        }.onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                onClickStart()
            }
        }
    }
}

struct Welcome_Previews: PreviewProvider {
    static var previews: some View {
        Welcome(onClickStart: {})
    }
}
