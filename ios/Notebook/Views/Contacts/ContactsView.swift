//
//  ContactsList.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 19/01/2021.
//

import SwiftUI
import Logging
import Combine

struct ContactsView: View {
    
    @State private var isPresentingSearchViewModal = false
    @ObservedObject var viewModel: ViewModel = ViewModel()

    var body: some View {
        NavigationView {
            contentView(state: viewModel.state)
                .onAppear {
                    self.viewModel.loadContacts()
                }
                .navigationBarTitle("contacts_list.contacts")
                .navigationBarItems(trailing: Button("contacts_list.add") {
                    self.isPresentingSearchViewModal.toggle()
                })
                .sheet(isPresented: $isPresentingSearchViewModal) {
                    SearchView(isPresented: self.$isPresentingSearchViewModal)
                }
        }
    }
    
    @ViewBuilder
    func contentView(state: ViewModel.State) -> some View {
        switch viewModel.state {
        case .loading:
            Spinner()
        case .loaded(let contacts):
            switch contacts.count {
            case 0:
                VStack {
                    Text("contacts_list.no_contacts")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding()
            default:
                List(contacts) { contact in
                    NavigationLink(destination: ContactDetailView(contact: contact)) {
                        HStack(spacing: 12) {
                            ProfilePicture(avatarURL: contact.avatarURL)
                            NameView(prefix: contact.prefix, givenName: contact.givenName, familyName: contact.familyName, suffix: contact.suffix)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        case .error:
            VStack(spacing: 24) {
                Text("contacts_list.an_error_occured")
                Button("contacts_list.try_again") {
                    self.viewModel.loadContacts()
                }
            }
        }
        
    }
}

struct NameView: View {
    let prefix: String?
    let givenName: String
    let familyName: String
    let suffix: String?
    
    var body: some View {
        HStack(spacing: 5) {
            if let prefix = prefix {
                Text(prefix)
            }
            Text(familyName.uppercased())
                .fontWeight(.semibold)
                .lineLimit(1)
            Text(givenName.capitalized)
                .lineLimit(1)
            if let suffix = suffix {
                Text(suffix)
            }
        }
    }
}

extension ContactsView {
    class ViewModel: ObservableObject {
        enum State {
            case loading
            case loaded(contacts: [Contact])
            case error
        }

        @Published private(set) var state: State

        init(state: State = .loading) {
            self.state = state
        }
        
        func loadContacts() {
            URLSession.shared.load(Resource<[Contact]>(get: .contacts)) { result in
                switch result {
                case .success(let contacts):
                    self.state = .loaded(contacts: contacts)
                case .failure:
                    self.state = .error
                }
            }
        }
    }
}

struct ContactsList_Previews: PreviewProvider {    
    static var previews: some View {
        ContactsView(viewModel: ContactsView.ViewModel(state: .loaded(contacts: [Contact.antoine, Contact.alice, Contact.donHenri])))
        ContactsView(viewModel: ContactsView.ViewModel())
    }
}
