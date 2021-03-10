//
//  DetailsView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import SwiftUI

struct DetailsView: View {
    @State var status: Status = .loading
    @SwiftUI.Environment(\.editMode) var editMode

    enum Status {
        case loading
        case loaded(Details)
        case error
    }

    var body: some View {
        switch status {
        case .loading:
            Text("details_view.loading")
                .onAppear {
                    URLSession.shared.load(API.currentUserDetails) { result in
                        switch result {
                        case .success(let details):
                            self.status = .loaded(details)
                        case .failure:
                            self.status = .error
                        }
                    }
                }
        case .loaded(var details):
            VStack {
                if editMode?.wrappedValue == .inactive {
                    DefaultView(details: details)
                } else {
                    EditView(details: .init(get: { () -> Details in
                        details
                    }, set: { details in
                        self.status = .loaded(details)
                    })).onDisappear {
                        details.filterEmails()
                        details.filterPhoneNumbers()
                        details.filterAddresses()
                        URLSession.shared.load(API.updateCurrentUserDetails(details: details)) { _ in }
                        self.status = .loaded(details)
                    }
                }
            }
            .navigationBarTitle("details_view.my_details")
            .navigationBarItems(trailing: EditButton())
        case .error:
            Text("details_view.an_error_occured")
        }
    }
}

struct DefaultView: View {
    var details: Details

    var body: some View {
        List {
            Section {
                Text(details.firstName)
                Text(details.lastName)
            }
            Section(header: Text("details_view.emails")) {
                ForEach(details.emails, id: \.self) { email in
                    Text(email)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            Section(header: Text("details_view.phone_numbers")) {
                ForEach(details.phoneNumbers, id: \.self) { phoneNumber in
                    Text(phoneNumber)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            Section(header: Text("details_view.addresses")) {
                ForEach(details.addresses, id: \.self) { address in
                    AddressView(address: address)
                }
            }
        }
        .modifier(GroupedListModifier())
    }
}

struct EditView: View {
    @Binding var details: Details
    
    var body: some View {
        List {
            Section {
                TextField("details_view.first_name", text: $details.firstName)
                TextField("details_view.last_name", text: $details.lastName)
            }
            Section(header: Text("details_view.emails")) {
                ForEach(details.emails.indices, id: \.self) { i in
                    TextField("details_view.email", text: $details.emails[i])
                }.onDelete(perform: deleteEmails)
                Button("details_view.add_email") {}.onTapGesture {
                    details.emails.append("")
                }
            }
            Section(header: Text("details_view.phone_numbers")) {
                ForEach(details.phoneNumbers.indices, id: \.self) { i in
                    TextField("details_view.phone_number", text: $details.phoneNumbers[i])
                }.onDelete(perform: deletePhoneNumbers)
                Button("details_view.add_phone_number") {}.onTapGesture {
                    details.phoneNumbers.append("")
                }
            }
            Section(header: Text("details_view.addresses")) {
                ForEach(details.addresses.indices, id: \.self) { i in
                    EditAddressView(address: $details.addresses[i])
                }.onDelete(perform: deleteAddresses)
                Button("details_view.add_address") {}.onTapGesture {
                    details.addresses.append(.empty)
                }
            }
        }
        .modifier(GroupedListModifier())
    }

    func deleteEmails(_ offsets: IndexSet) {
        details.emails.remove(atOffsets: offsets)
    }

    func deletePhoneNumbers(_ offsets: IndexSet) {
        details.phoneNumbers.remove(atOffsets: offsets)
    }

    func deleteAddresses(_ offsets: IndexSet) {
        details.addresses.remove(atOffsets: offsets)
    }
}

struct DetailsView_Previews: PreviewProvider {
    static var previews: some View {
        DetailsView(status: .loaded(Details(firstName: "Antoine",
                                            lastName: "DAUGUET",
                                            emails: ["person19@example.com"],
                                            phoneNumbers: ["06 00 00 00 03", "+33 6 00 00 00 01"],
                                            addresses: [Address(street: "1 rue de la Paix",
                                                                streetLine2: "",
                                                                postalCode: "75002",
                                                                city: "FRANCE",
                                                                country: "FRANCE")])))
    }
}
