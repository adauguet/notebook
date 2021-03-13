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
        }.navigationViewStyle(StackNavigationViewStyle())
    }
    
    @ViewBuilder
    func contentView(state: ViewModel.State) -> some View {
        switch viewModel.state {
        case .loading:
            LoadingView()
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
                .frame(maxWidth: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/, maxHeight: /*@START_MENU_TOKEN@*/.infinity/*@END_MENU_TOKEN@*/)
                .padding()
            default:
                List(contacts) { contact in
                    NavigationLink(destination: ContactDetailView(contact: contact)) {
                        HStack(spacing: 5) {
                            Text(contact.lastName).fontWeight(.semibold)
                            Text(contact.firstName)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        case .error:
            Text("contacts_list.an_error_occured")
            Button("contacts_list.try_again") {
                self.viewModel.loadContacts()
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
    static let antoine = Contact(id: 1, firstName: "Antoine", lastName: "DAUGUET", emails: [], phoneNumbers: [], addresses: [])
    static let alice = Contact(id: 2, firstName: "Alice", lastName: "DAUGUET", emails: [], phoneNumbers: [], addresses: [])
    
    static var previews: some View {
        ContactsView(viewModel: ContactsView.ViewModel(state: .loaded(contacts: [antoine, alice])))
        ContactsView(viewModel: ContactsView.ViewModel())
    }
}
