//
//  ContactDetailView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import CoreLocation
import SwiftUI

struct ContactUserView: View {
    let user: Contact.User

    @State private var coordinate: Coordinate?

    var body: some View {
        GeometryReader { g in
            ScrollView {
                VStack {
                    ProfilePicture(avatarURL: user.avatarURL, size: 150)
                        .padding(top: 80)
                        .shadow(radius: 5)                    
                    Text(user.fullName).font(.title)
                    if let previousFamilyName = user.previousFamilyName {
                        Text(previousFamilyName).foregroundColor(.gray)
                    }
                }
                List {
                    if user.phoneNumbers.isNotEmpty {
                        Section(header: Text("contact_detail_view.phone_numbers")) {
                            ForEach(user.phoneNumbers, id: \.self) { phoneNumber in
                                Button(phoneNumber) {
                                    let str = phoneNumber.filter { !" ".contains($0) }
                                    if let url = URL(string: "tel:\(str)") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            }
                        }
                    }
                    if user.emails.isNotEmpty {
                        Section(header: Text("contact_detail_view.emails")) {
                            ForEach(user.emails, id: \.self) { email in
                                Button(email) {
                                    if let url = URL(string: "mailto:\(email)") {
                                        UIApplication.shared.open(url)
                                    }
                                }
                            }
                        }
                    }
                    if user.addresses.isNotEmpty {
                        Section(header: Text("contact_detail_view.addresses")) {
                            ForEach(user.addresses, id: \.self) { address in
                                Button { address.open { coordinate in
                                    self.coordinate = coordinate
                                }} label: {
                                    AddressView(address: address)
                                }
                            }
                        }
                    }
                }
                .listStyle(InsetGroupedListStyle())
                .navigationBarTitle("", displayMode: .automatic)
                .frame(height: g.size.height)
            }
            .background(Color(UIColor.systemGray6))
            .edgesIgnoringSafeArea(.vertical)
            .actionSheet(item: $coordinate) { coordinate in
                NavigateActionSheet(coordinate: coordinate.data)
            }
        }
    }
}

struct ContactUserView_Previews: PreviewProvider {
    static var previews: some View {
        ContactUserView(user: .alice)
        ContactUserView(user: .donHenri)
    }
}
