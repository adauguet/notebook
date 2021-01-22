//
//  ContactsList.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI
import Logging
import Combine

struct ContactsList: View {
    
    @State private var isPresentingSearchViewModal = false
    @ObservedObject var viewModel: ViewModel = ViewModel()
    
    var body: some View {
        NavigationView {
            List(viewModel.contacts) { contact in
                NavigationLink(destination: ContactDetailView(contact: contact)) {
                    HStack {
                        Text(contact.lastName)
                        Text(contact.firstName)
                    }
                }
            }
            .listStyle(PlainListStyle())
            .onAppear {
                self.viewModel.loadContacts()
            }
            .navigationBarTitle("Contacts")
            .navigationBarItems(trailing: Button("Ajouter") {
                self.isPresentingSearchViewModal.toggle()
            })
            .sheet(isPresented: $isPresentingSearchViewModal) {
                Search(isPresented: self.$isPresentingSearchViewModal)
            }
        }
    }
}



extension ContactsList {
    class ViewModel: ObservableObject {
        init(contacts: [Contact] = []) {
            self.contacts = contacts
        }
        
        @Published private(set) var contacts: [Contact]
        
        func loadContacts() {
            WebService().getContacts { contacts in
                self.contacts = contacts
            }
        }
    }
}

struct ContactsList_Previews: PreviewProvider {
    static let antoine = Contact(id: 1, firstName: "Antoine", lastName: "DAUGUET", emails: [], phoneNumbers: [], addresses: [])
    static let alice = Contact(id: 2, firstName: "Alice", lastName: "DAUGUET", emails: [], phoneNumbers: [], addresses: [])
    
    static var previews: some View {
        ContactsList(viewModel: ContactsList.ViewModel(contacts: [antoine, alice]))
    }
}
