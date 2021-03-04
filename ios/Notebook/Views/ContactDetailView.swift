//
//  ContactDetailView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI

struct ContactDetailView: View {
    let contact: Contact

    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Spacer()
                HStack {
                    Text(contact.firstName)
                    Text(contact.lastName)
                }.font(.system(.title))
                Spacer()
            }.padding()
            List {
                Section(header: Text("contact_detail_view.emails")) {
                    ForEach(contact.emails, id: \.self) { email in
                        Button(email) {
                            if let url = URL(string: "mailto:\(email)") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                }
                Section(header: Text("contact_detail_view.phone_numbers")) {
                    ForEach(contact.phoneNumbers, id: \.self) { phoneNumber in
                        Button(phoneNumber) {
                            let str = phoneNumber.filter { !" ".contains($0)}
                            if let url = URL(string: "tel:\(str)") {
                                UIApplication.shared.open(url)
                            }
                        }
                    }
                }
                Section(header: Text("contact_detail_view.addresses")) {
                    ForEach(contact.addresses, id: \.self) { address in
                        AddressView(address: address)
                    }
                }
            }.modifier(GroupedListModifier())
        }
    }
}

struct GroupedListModifier: ViewModifier {
    func body(content: Content) -> some View {
        Group {
            if #available(iOS 14, *) {
                content
                    .listStyle(InsetGroupedListStyle())
            } else {
                content
                    .listStyle(GroupedListStyle())
            }
        }
    }
}

struct AddressView: View {
    let address: Address
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ifNotEmpty(string: address.street)
            ifNotEmpty(string: address.streetLine2)
            HStack(spacing: 5) {
                ifNotEmpty(string: address.postalCode)
                Text(address.city)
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
        }
    }
}

struct ContactDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let contact = Contact(id: 1,
                              firstName: "Antoine",
                              lastName: "DAUGUET",
                              emails: [
                                "person19@example.com",
                                "person8@example.com",
                              ],
                              phoneNumbers: ["06 00 00 00 03", "02 00 00 00 07"],
                              addresses: [
                                  Address(street: "1 rue de la Paix",
                                          streetLine2: "",
                                          postalCode: "75002",
                                          city: "PARIS",
                                          country: "FRANCE"),
                                  Address(street: "10 rue des Lilas",
                                          streetLine2: "",
                                          postalCode: "69001",
                                          city: "LYON",
                                          country: ""),
                              ])
        ContactDetailView(contact: contact)
    }
}
