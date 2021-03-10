//
//  InviteView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 10/03/2021.
//

import SwiftUI

struct InviteView: View {
    
    @State var email: String = ""
    
    var body: some View {
        VStack(spacing: 32) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                TextField("", text: $email)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            Button("Send invite") {
                
            }
        }.padding()
    }
}

extension InviteView {
    class InviteViewModel {
        enum State {
            case idle
            case loading
            case success
            case error
        }
    }
}

struct InviteView_Previews: PreviewProvider {
    static var previews: some View {
        InviteView()
    }
}
