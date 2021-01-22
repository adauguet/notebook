//
//  Search.swift
//  Notebook
//
//  Created by Antoine DAUGUET on 21/01/2021.
//

import SwiftUI
import Combine

struct Search: View {
    @Binding var isPresented: Bool
    @ObservedObject var viewModel = SearchViewModel()
    
    var body: some View {
        NavigationView {
            VStack {
                SearchBar(text: $viewModel.searchText, placeholder: "Rechercher")
                List(viewModel.users) { user in
                    HStack {
                        Text(user.lastName)
                        Text(user.firstName)
                    }
                    Spacer()
                    switch user.status {
                    case .user:
                        Text("user").foregroundColor(Color.gray)
                    case .requested:
                        Text("requested")
                    case .requesting:
                        Text("requesting")
                    case .contact:
                        Text("contact")
                    }
                }
                .listStyle(PlainListStyle())
                .navigationBarTitle("Ajouter")
                .navigationBarItems(trailing: Button("Fermer") {
                    self.isPresented.toggle()
                })
            }
        }
    }
}

class SearchViewModel: ObservableObject {
    var subscription: Set<AnyCancellable> = []
    @Published var searchText: String = ""
    @Published private(set) var users: [User] = []
    
    init() {
        $searchText
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { string in
                WebService().getUsers(query: string) { users in
                    self.users = users
                }
            }
            .store(in: &subscription)
    }
}

struct Search_Preview: PreviewProvider {
    static var previews: some View {
        Search(isPresented: .constant(true))
    }
}
