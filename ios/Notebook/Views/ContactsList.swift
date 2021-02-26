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
            contentView(state: viewModel.state)
                .onAppear {
                    self.viewModel.loadContacts()
                }
                .navigationBarTitle("Contacts")
                .navigationBarItems(trailing: Button("Ajouter") {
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
            ProgressView()
        case .loaded(let contacts):
            switch contacts.count {
            case 0:
                VStack {
                    Text("Aucun contact")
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
                            Text(contact.lastName)
                            Text(contact.firstName)
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        case .error:
            Text("Une erreur s'est produite")
            Button("Recommencer") {
                self.viewModel.loadContacts()
            }
        }
        
    }
}

extension ContactsList {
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
            WebService().getContacts { results in
                switch results {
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
        ContactsList(viewModel: ContactsList.ViewModel(state: .loaded(contacts: [antoine, alice])))
        ContactsList(viewModel: ContactsList.ViewModel())
    }
}
