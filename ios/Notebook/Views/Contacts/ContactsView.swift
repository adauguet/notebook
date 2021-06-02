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
    @State private var isPresentingCreateCard = false
    @ObservedObject var viewModel = ViewModel()
    @State private var isPresentingActionSheet = false
    
    var body: some View {
        NavigationView {
            ContentView(viewModel: viewModel)
                .onAppear {
                    self.viewModel.loadContacts()
                }
                .navigationBarTitle("contacts_list.contacts")
                .navigationBarItems(trailing: Button("contacts_list.add") {
                    self.isPresentingActionSheet = true
                })
                .actionSheet(isPresented: $isPresentingActionSheet, content: {
                    ActionSheet(title: Text("contacts_list.new_contact"), message: nil, buttons: [
                        .default(Text("contacts_list.search_user"), action: { isPresentingSearchViewModal = true }),
                        .default(Text("contacts_list.create_card"), action: { isPresentingCreateCard = true }),
                        .cancel()
                    ])
                })
                .sheet(isPresented: $isPresentingSearchViewModal) {
                    SearchView(isPresented: self.$isPresentingSearchViewModal)
                }
                .sheet(isPresented: $isPresentingCreateCard) {
                    ContactCardCreateView(isPresented: self.$isPresentingCreateCard, viewModel: ContactCardCreateView.ViewModel(card: .empty))
                }
        }.navigationViewStyle(StackNavigationViewStyle())
    }
    
    struct ContentView: View {
        @ObservedObject var viewModel: ViewModel
        @State private var searchQuery: String = ""
        
        var body: some View {
            switch viewModel.state {
            case .loading:
                Spinner()
            case .loaded(let contacts):
                ContactsListView(contacts: contacts)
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
}

struct ContactsListView: View {
    
    @State private var searchQuery: String = ""
    
    let contacts: [Contact]
    
    var filteredContacts: [Contact] {
        if searchQuery.isEmpty { return contacts }
        return contacts.filter {
            searchQuery.words.contains(where: $0.fullName.localizedCaseInsensitiveContains)
        }
    }
    
    var body: some View {
        VStack {
            SearchBar(text: $searchQuery, placeholder: NSLocalizedString("contacts_list.search", comment: ""))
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
                List(filteredContacts) { contact in
                    switch contact {
                    case .card(let card):
                        NavigationLink(destination: ContactCardView(card: card)) {
                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(Color(UIColor.systemGray5))
                                    .frame(maxWidth: 5, maxHeight: .infinity, alignment: .center)
                                    .cornerRadius(100)
                                ProfilePicture(avatarURL: card.imageURL)
                                NameView(prefix: card.prefix, givenName: card.givenName, middleName: card.middleName, familyName: card.familyName, suffix: card.suffix)
                            }
                        }
                    case .user(let user):
                        NavigationLink(destination: ContactUserView(user: user)) {
                            HStack(spacing: 12) {
                                Rectangle()
                                    .fill(Color.Notebook.blue)
                                    .frame(maxWidth: 5, maxHeight: .infinity, alignment: .center)
                                    .cornerRadius(100)
                                ProfilePicture(avatarURL: user.avatarURL)
                                NameView(prefix: user.prefix, givenName: user.givenName, middleName: user.middleName, familyName: user.familyName, suffix: user.suffix)
                            }
                        }
                    }
                }
                .listStyle(PlainListStyle())
            }
        }
    }
}

struct NameView: View {
    let prefix: String?
    let givenName: String?
    let middleName: String?
    let familyName: String?
    let suffix: String?
    
    var body: some View {
        HStack(spacing: 5) {
            if let prefix = prefix, prefix.isNotEmpty {
                Text(prefix)
            }
            if let familyName = familyName, familyName.isNotEmpty {
                Text(familyName.uppercased()).fontWeight(.semibold)
            }
            if let middleName = middleName, middleName.isNotEmpty {
                Text(middleName.capitalized)
            }
            if let givenName = givenName, givenName.isNotEmpty {
                if let familyName = familyName, familyName.isNotEmpty {
                    Text(givenName.capitalized)
                } else {
                    Text(givenName.capitalized).fontWeight(.semibold)
                }
            }
            if let suffix = suffix, suffix.isNotEmpty {
                Text(suffix)
            }
        }.lineLimit(1)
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
            URLSession.shared.load(Resource<[Contact]>(get: .contactsV2)) { [weak self] result in
                switch result {
                case .success(let contacts):
                    self?.state = .loaded(contacts: contacts)
                case.failure(let error):
                    print(#function, error)
                    self?.state = .error
                }
            }
        }
    }
}

extension Contact {
    static let antoine = Contact.card(Card.antoine)
    static let victor = Contact.card(Card.victor)
    static let alice = Contact.user(User.alice)
    static let donHenri = Contact.user(User.donHenri)
}

struct ContactsList_Previews: PreviewProvider {    
    static var previews: some View {
        ContactsView(viewModel: ContactsView.ViewModel(state: .loaded(contacts: [Contact.antoine, Contact.victor, Contact.alice, Contact.donHenri])))
        ContactsView(viewModel: ContactsView.ViewModel())
    }
}
