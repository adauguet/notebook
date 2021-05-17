//
//  ContactDetailView.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import CoreLocation
import SwiftUI
import SDWebImageSwiftUI

struct ContactDetailView: View {
    @State private var coordinate: Coordinate?
    
    let contact: Contact

    var body: some View {
        GeometryReader { g in
            ScrollView {
                VStack {
                    if let avatarURL = contact.avatarURL {
                        WebImage(url: avatarURL)
                            .resizable()
                            .placeholder {
                                Image(systemName: "person.crop.circle.fill")
                                    .resizable()
                                    .foregroundColor(Color.white)
                            }
                            .indicator(.activity)
                            .background(Color(UIColor.systemGray4))
                            .transition(.fade(duration: 0.5))
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 200, height: 200, alignment: .center)
                            .clipShape(Circle())
                            .clipped()
                            .padding(EdgeInsets(top: 80, leading: 0, bottom: 20, trailing: 0))
                            .shadow(radius: 5)
                    } else {
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .foregroundColor(Color.white)
                            .frame(width: 200, height: 200, alignment: .center)
                            .padding(EdgeInsets(top: 80, leading: 0, bottom: 20, trailing: 0))
                    }
                    Text(contact.fullName).font(.title)
                    if let previousFamilyName = contact.previousFamilyName {
                        Text(previousFamilyName).foregroundColor(.gray)
                    }
                }
                List {
                    Section(header: Text("contact_detail_view.phone_numbers")) {
                        ForEach(contact.phoneNumbers, id: \.self) { phoneNumber in
                            Button(phoneNumber) {
                                let str = phoneNumber.filter { !" ".contains($0) }
                                if let url = URL(string: "tel:\(str)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                    }
                    Section(header: Text("contact_detail_view.emails")) {
                        ForEach(contact.emails, id: \.self) { email in
                            Button(email) {
                                if let url = URL(string: "mailto:\(email)") {
                                    UIApplication.shared.open(url)
                                }
                            }
                        }
                    }
                    Section(header: Text("contact_detail_view.addresses")) {
                        ForEach(contact.addresses, id: \.self) { address in
                            Button { openAddress(address: address) { coordinate in
                                self.coordinate = coordinate
                            }} label: {
                                AddressView(address: address)
                            }
                        }
                    }
                }
                .modifier(GroupedListModifier())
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

func openAddress(address: Address, success: @escaping (Coordinate) -> Void) {
    CLGeocoder().geocodeAddressString(address.string) { placemarks, error in
        if let error = error {
            return print("could not geocode address \(address.string): \(error)")
        }
        if let coordinate = placemarks?.first?.location?.coordinate {
            success(Coordinate(coordinate: coordinate))
        }
    }
}

func NavigateActionSheet(coordinate: CLLocationCoordinate2D) -> ActionSheet {

    var installedNavigationApps = [("Apple Maps", URL(appleMapsCoordinate: coordinate))]

    let googleURL = URL(googleMapsCoordinate: coordinate)
    if UIApplication.shared.canOpenURL(googleURL) {
        installedNavigationApps.append(("Google Maps", googleURL))
    }

    let wazeURL = URL(wazeCoordinate: coordinate)
    if UIApplication.shared.canOpenURL(wazeURL) {
        installedNavigationApps.append(("Waze", wazeURL))
    }

    var buttons: [ActionSheet.Button] = []
    for app in installedNavigationApps {
        let button: ActionSheet.Button = .default(Text(app.0)) {
            UIApplication.shared.open(app.1, options: [:], completionHandler: nil)
        }
        buttons.append(button)
    }
    buttons.append(.cancel())

    return ActionSheet(title: Text("contact_detail_view.navigation"), buttons: buttons)
}

struct ContactDetailView_Previews: PreviewProvider {
    static var previews: some View {
        ContactDetailView(contact: Contact.antoine)
        ContactDetailView(contact: Contact.alice)
        ContactDetailView(contact: Contact.donHenri)
    }
}

struct Coordinate: Hashable {
    let latitude: Double
    let longitude: Double
    
    init(coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
    
    var data: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

extension Coordinate: Identifiable {
    var id: Int {
        return self.hashValue
    }
}

extension URL {
    init(appleMapsCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "http://maps.apple.com/?daddr=\(coordinate.latitude),\(coordinate.longitude)")!
    }
    
    init(googleMapsCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "comgooglemaps://?daddr=\(coordinate.latitude),\(coordinate.longitude)&directionsmode=driving")!
    }
    
    init(wazeCoordinate coordinate: CLLocationCoordinate2D) {
        self.init(string: "waze://?ll=\(coordinate.latitude),\(coordinate.longitude)&navigate=yes")!
    }
}
