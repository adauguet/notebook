//
//  EditAddressView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 08/03/2021.
//

import SwiftUI

struct EditAddressView: View {
    @Binding var address: Address
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            TextField("Street", text: $address.street)
            TextField("Street line 2", text: $address.streetLine2)
            HStack(spacing: 5) {
                TextField("Postcode", text: $address.postalCode)
                    .fixedSize()
                TextField("City", text: $address.city)
            }
            TextField("Country", text: $address.country)
        }
    }
}

struct EditAddressView_Previews: PreviewProvider {
    static var previews: some View {
        EditAddressView(address: .constant(Address(street: "", streetLine2: "", postalCode: "", city: "MONTIGNY LE BRETONNEUX", country: "")))
    }
}
