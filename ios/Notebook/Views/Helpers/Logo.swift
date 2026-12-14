//
//  Logo.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import SwiftUI

struct Logo: View {
    let size: CGFloat
    
    init(size: CGFloat = 24) {
        self.size = size
    }

    var body: some View {
        HStack(spacing: 0) {
            Text("Co")
                .foregroundColor(Color("red"))
            Text("Répertoire")
                .foregroundColor(Color("blue"))
        }.font(.system(size: size, weight: .heavy))
    }
}

struct Logo_Previews: PreviewProvider {
    static var previews: some View {
        Logo(size: 32)
            .previewLayout(.fixed(width: 300, height: 100.0))
    }
}
