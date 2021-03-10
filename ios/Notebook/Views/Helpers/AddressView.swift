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
        VStack(alignment: .leading, spacing: 2) {
            ifNotEmpty(string: address.street)
            ifNotEmpty(string: address.streetLine2)
            HStack(spacing: 5) {
                ifNotEmpty(string: address.postalCode)
                Text(address.city)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            ifNotEmpty(string: address.country)
        }
    }
    
    @ViewBuilder
    func ifNotEmpty(string: String) -> some View {
        if string.isEmpty {
            EmptyView()
        } else {
            Text(string)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
}
