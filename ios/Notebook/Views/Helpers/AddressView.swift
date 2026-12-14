//
//  AddressView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import SwiftUI

struct AddressView: View {
    let address: Address
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                IfNotEmpty(string: address.street)
                IfNotEmpty(string: address.streetLine2)
                HStack(spacing: 5) {
                    IfNotEmpty(string: address.postalCode)
                    Text(address.city)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                IfNotEmpty(string: address.country)
            }
            Spacer()
        }
    }
}

struct IfNotEmpty: View {
    let string: String
    
    var body: some View {
        if string.isNotEmpty {
            Text(string)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
}

struct AddressViewPreview: PreviewProvider {
    static var previews: some View {
        AddressView(address: .impasseDuClosDuVieuxChene).padding()
    }
}
