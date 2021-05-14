//
//  PhoneNumbers.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 12/05/2021.
//

import SwiftUI

import SwiftUI

struct ConfirmPhoneNumbers: View {
    let phoneNumber: String
    let onClickBack: () -> Void
    let onClickFinish: () -> Void
    
    @State private var phoneNumbers: [String] = []
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button("Back", action: onClickBack)
                Spacer()
            }
            Spacer()
            Logo()
            Text("Please confirm your phone number").font(.headline)
            VStack(alignment: .leading, spacing: 16) {
                ForEach(phoneNumbers.indices, id: \.self) { i in
                    HStack {
                        TextField("Email", text: $phoneNumbers[i])
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button(action: {
                            phoneNumbers.remove(at: i)
                        }, label: {
                            Image(systemName: "multiply")
                        })
                    }
                }
                if phoneNumbers.count < 5 {
                    Button("Add phone number") {
                        phoneNumbers.append("")
                    }
                }
            }
            Spacer()
            HStack {
                Button("Skip", action: onClickFinish)
                Spacer()
                Button("Finish", action: onClickFinish)
                    .buttonStyle(FilledButtonStyle2())
            }
        }
        .padding()
        .onAppear {
            phoneNumbers = [phoneNumber]
        }
    }
}

struct PhoneNumbers_Previews: PreviewProvider {
    static var previews: some View {
        ConfirmPhoneNumbers(phoneNumber: "06 00 00 00 03", onClickBack: {}, onClickFinish: {})
    }
}
