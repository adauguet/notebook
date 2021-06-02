//
//  CardView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 26/05/2021.
//

import SwiftUI
import SDWebImageSwiftUI

struct ContactCardView: View {
    
    @State var card: Card

    @State private var coordinate: Coordinate?
    @SwiftUI.Environment(\.editMode) var editMode

    var body: some View {
        if editMode?.wrappedValue == .inactive {
            GeometryReader { g in
                ScrollView {
                    VStack {
                        WebImage(url: card.imageURL)
                            .resizable()
                            .placeholder {
                                ZStack {
                                    LinearGradient(gradient: Gradient(colors: [Color(UIColor.systemGray2), Color(UIColor.systemGray)]), startPoint: .top, endPoint: .bottom)
                                    .mask(
                                        Image(systemName: "person.crop.circle.fill")
                                            .resizable()
                                            .frame(width: 200, height: 200, alignment: .center)
                                            .padding()
                                            .aspectRatio(contentMode: .fit)
                                    )
                                }
                                .frame(width: 200, height: 200, alignment: .center)
                            }
                            .indicator(.activity)
                            .transition(.fade(duration: 0.5))
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 200, height: 200, alignment: .center)
                            .clipShape(Circle())
                            .clipped()
                            .padding(EdgeInsets(top: 80, leading: 0, bottom: 20, trailing: 0))
                            .shadow(radius: 5)
                        Text(card.fullName).font(.title)
                        if let previousFamilyName = card.previousFamilyName {
                            Text(previousFamilyName).foregroundColor(.gray)
                        }
                    }
                    List {
                        if card.phoneNumbers.isNotEmpty {
                            Section(header: Text("contact_detail_view.phone_numbers")) {
                                ForEach(card.phoneNumbers, id: \.self) { phoneNumber in
                                    Button(phoneNumber) {
                                        let str = phoneNumber.filter { !" ".contains($0) }
                                        if let url = URL(string: "tel:\(str)") {
                                            UIApplication.shared.open(url)
                                        }
                                    }
                                }
                            }
                        }
                        if card.emails.isNotEmpty {
                            Section(header: Text("contact_detail_view.emails")) {
                                ForEach(card.emails, id: \.self) { email in
                                    Button(email) {
                                        if let url = URL(string: "mailto:\(email)") {
                                            UIApplication.shared.open(url)
                                        }
                                    }
                                }
                            }
                        }
                        if card.addresses.isNotEmpty {
                            Section(header: Text("contact_detail_view.addresses")) {
                                ForEach(card.addresses, id: \.self) { address in
                                    Button { openAddress(address: address) { coordinate in
                                        self.coordinate = coordinate
                                    }} label: {
                                        AddressView(address: address)
                                    }
                                }
                            }
                        }
                    }
                    .modifier(GroupedListModifier())
                    .navigationBarTitle("", displayMode: .large)
                    .frame(height: g.size.height)

                }
                .background(Color(UIColor.systemGray6))
                .edgesIgnoringSafeArea(.vertical)
                .navigationBarItems(trailing: Button("contact_detail_view.edit", action: {
                    editMode?.wrappedValue = .active
                }))
            }
        } else {
            let editViewModel = ContactCardEditView.ViewModel(card: card)
            ContactCardEditView(viewModel: editViewModel)
                .navigationBarTitle("", displayMode: .inline)
                .navigationBarItems(trailing: Button("contact_detail_view.done", action: {
                    editViewModel.onClickDone {
                        editMode?.wrappedValue = .inactive
                    } success: { card in
                        self.card = card
                        editMode?.wrappedValue = .inactive
                    }
                }))
        }
    }
}

struct ContactCardView_Previews: PreviewProvider {
    static var previews: some View {
        ContactCardView(card: .antoine)
    }
}
