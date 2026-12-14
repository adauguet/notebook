//
//  DetailsView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 05/03/2021.
//

import SwiftUI

struct CurrentUserView: View {
    @State var status: Status = .loading
    @SwiftUI.Environment(\.editMode) var editMode
    @Binding var isNavigationBarHidden: Bool
    
    enum Status {
        case loading
        case loaded(CurrentUserData)
        case error
    }

    var body: some View {
        switch status {
        case .loading:
            Text("details_view.loading")
                .onAppear {
                    URLSession.shared.load(Resource<CurrentUserData>(get: .user)) { result in
                        switch result {
                        case .success(let currentUserData):
                            self.status = .loaded(currentUserData)
                        case .failure:
                            self.status = .error
                        }
                    }
                }
        case .loaded(var currentUserData):
            VStack {
                if editMode?.wrappedValue == .inactive {
                    DefaultView(currentUserData: currentUserData)
                } else {
                    EditView(currentUserData: .init(get: {
                        currentUserData
                    }, set: { currentUserData in
                        self.status = .loaded(currentUserData)
                    })).onDisappear {
                        currentUserData.filterEmails()
                        currentUserData.filterPhoneNumbers()
                        currentUserData.filterAddresses()
                        URLSession.shared.load(Resource<()>(put: .user, body: currentUserData)) { _ in }
                        self.status = .loaded(currentUserData)
                    }
                }
            }
            .navigationBarTitle("details_view.my_details")
            .navigationBarItems(trailing: EditButton())
            .onAppear {
                isNavigationBarHidden = false
            }
        case .error:
            Text("details_view.an_error_occured")
        }
    }
}

struct DefaultView: View {
    var currentUserData: CurrentUserData

    var body: some View {
        List {
            Section {
                Text(currentUserData.givenName)
                Text(currentUserData.familyName)
            }
            Section(header: Text("details_view.phone_numbers")) {
                ForEach(currentUserData.phoneNumbers, id: \.self) { phoneNumber in
                    Text(phoneNumber)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            Section(header: Text("details_view.emails")) {
                ForEach(currentUserData.emails, id: \.self) { email in
                    Text(email)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            Section(header: Text("details_view.addresses")) {
                ForEach(currentUserData.addresses, id: \.self) { address in
                    AddressView(address: address)
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }
}

struct EditView: View {
    @Binding var currentUserData: CurrentUserData
    
    var body: some View {
        List {
            Section {
                TextField("details_view.first_name", text: $currentUserData.givenName)
                TextField("details_view.last_name", text: $currentUserData.familyName)
            }
            Section(header: Text("details_view.phone_numbers")) {
                ForEach(currentUserData.phoneNumbers.indices, id: \.self) { i in
                    TextField("details_view.phone_number", text: $currentUserData.phoneNumbers[i])
                }.onDelete(perform: deletePhoneNumbers)
                Button("details_view.add_phone_number") {}.onTapGesture {
                    currentUserData.phoneNumbers.append("")
                }
            }
            Section(header: Text("details_view.emails")) {
                ForEach(currentUserData.emails.indices, id: \.self) { i in
                    TextField("details_view.email", text: $currentUserData.emails[i])
                }.onDelete(perform: deleteEmails)
                Button("details_view.add_email") {}.onTapGesture {
                    currentUserData.emails.append("")
                }
            }
            Section(header: Text("details_view.addresses")) {
                ForEach(currentUserData.addresses.indices, id: \.self) { i in
                    EditAddressView(address: $currentUserData.addresses[i])
                }.onDelete(perform: deleteAddresses)
                Button("details_view.add_address") {}.onTapGesture {
                    currentUserData.addresses.append(.empty)
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
    }

    func deleteEmails(_ offsets: IndexSet) {
        currentUserData.emails.remove(atOffsets: offsets)
    }

    func deletePhoneNumbers(_ offsets: IndexSet) {
        currentUserData.phoneNumbers.remove(atOffsets: offsets)
    }

    func deleteAddresses(_ offsets: IndexSet) {
        currentUserData.addresses.remove(atOffsets: offsets)
    }
}

struct CurrentUserView_Previews: PreviewProvider {
    static let currentUserData = CurrentUserData(givenName: "Antoine",
                                 familyName: "DAUGUET",
                                 avatarURL: URL(string: "https://storage.googleapis.com/notebook-avatars/931cc3b9-c204-4bce-b0b0-32d8f283268c"),
                                 phoneNumbers: ["06 00 00 00 03", "+33 6 00 00 00 01"],
                                 emails: ["person19@example.com"],
                                 addresses: [Address.rueDeLEglise])
    static var previews: some View {
        CurrentUserView(status: .loaded(currentUserData), isNavigationBarHidden: .constant(false))
        CurrentUserView(status: .loaded(currentUserData), isNavigationBarHidden: .constant(false)).environment(\.editMode, .constant(EditMode.active))
    }
}
